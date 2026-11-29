"""Run against an isolated demo instance. Creates booking and event test records."""
import json
import os
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import date, timedelta
from threading import Barrier
from urllib.request import Request, urlopen
from urllib.error import HTTPError

base = os.environ["TEST_URL"].rstrip("/") + "/api"
def call(method, path, data=None, token=None, expected=(200,)):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    request = Request(base + path, method=method, headers=headers,
                      data=json.dumps(data).encode() if data is not None else None)
    try:
        with urlopen(request, timeout=15) as response:
            status, body = response.status, response.read()
    except HTTPError as error:
        status, body = error.code, error.read()
    assert status in expected, (method, path, status, body[:400])
    try:
        return status, json.loads(body)
    except ValueError:
        return status, body.decode()

def login(role):
    return call("POST", "/auth/login", {"email":("campusclub@lnmiit.in" if role=="club" else "admin@clubbook.local"),
        "password":os.environ["TEST_"+role.upper()+"_PASSWORD"]})[1]["token"]

admin, club = login("admin"), login("club")
room = {"id":str(uuid.uuid4()), "name":"QA seminar room","building":"Test campus","capacity":25}
for token in [None,club]:
    for verb, path in [("POST","/rooms"),("PUT","/rooms/"+room["id"]),("DELETE","/rooms/"+room["id"])]:
        call(verb,path,room,token,(401,403))
call("POST","/rooms",room,admin)
room_id = room["id"]
day = str(date.today()+timedelta(days=8))
booking = {"roomId":room_id,"purpose":"Testing","attendees":20,"date":day,"startTime":"09:00","endTime":"10:00"}
for invalid in [{"roomId":"missing"},{"attendees":26},{"attendees":0},{"date":"2000-01-01"},
                {"startTime":"bad"},{"date":"bad"},{"endTime":"09:00"}]:
    call("POST","/bookings",booking|invalid,club,(400,))
call("POST","/bookings",booking,admin,(403,))
def create(data):
    return call("POST","/bookings",data,club)[1]
first,second=create(booking),create(booking)
assert first["status"]=="PENDING" and first["clubName"]=="Campus Club"
barrier = Barrier(2)
def approve(record):
    barrier.wait()
    return call("PUT","/bookings/"+record["id"]+"/approve",token=admin,expected=(200,409))[0]
with ThreadPoolExecutor(2) as pool:
    assert sorted(pool.map(approve,[first,second]))==[200,409]
def search(start,end,seats):
    return call("GET",f"/rooms/available?date={day}&startTime={start}&endTime={end}&attendees={seats}")[1]
assert not any(r["id"]==room_id for r in search("09:15","09:45",10))
assert any(r["id"]==room_id for r in search("10:00","11:00",25))
assert not any(r["id"]==room_id for r in search("10:00","11:00",26))
for decision,start,end in [("approve","10:00","11:00"),("reject","11:00","12:00")]:
    event = call("POST","/events/create-with-booking",{"booking":booking|{"startTime":start,"endTime":end},
          "event":{"title":"QA club workshop","date":"2000-01-01","expectedAttendees":999}},club)[1]
    assert event["date"]==day and event["expectedAttendees"]==20
    call("PUT","/bookings/"+event["bookingId"]+"/approve",token=admin,expected=(409,))
    assert event["id"] not in [e["id"] for e in call("GET","/events")[1]]
    decided=call("PUT","/events/"+event["id"]+"/"+decision,token=admin)[1]
    linked=next(b for b in call("GET","/bookings",token=club)[1] if b["id"]==event["bookingId"])
    assert decided["status"]==linked["status"]==("APPROVED" if decision=="approve" else "REJECTED")
    assert (event["id"] in [e["id"] for e in call("GET","/events")[1]])==(decision=="approve")
call("PUT","/rooms/"+room_id,room|{"capacity":5},admin,(400,))
for verb in ("GET","PUT","DELETE"):
    call(verb,"/rooms/missing-"+room_id,room if verb=="PUT" else None,admin,(404,))
call("DELETE","/rooms/"+room_id,token=admin,expected=(400,))
print("Passed role checks, validation, competing approvals, availability, adjacency, event decisions, publication and room history protection.")
