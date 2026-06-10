from app.services.booking_service import slot_label


def test_slot_label_formats_12h_window() -> None:
    assert slot_label(6, 7) == "6:00 AM - 7:00 AM"
    assert slot_label(12, 13) == "12:00 PM - 1:00 PM"
