# Rendered accessibility screening

Source: 42f71db (the receipt pins its full revision). Before the fix, the
representative 320px projects index overflowed to 410px in both themes, and
sampled text contrast failed on nine of 16 desktop theme/page combinations.
After the fix, real Firefox produced 728 passing layout rows, 192 passing
keyboard focus observations and 32 passing sampled-contrast page observations.

Run the test-only external browser harness with Python 3, Selenium, Pillow,
Firefox and geckodriver:

    FIREFOX_BIN=/path/to/firefox GECKODRIVER_BIN=/path/to/geckodriver python3 test/site_accessibility_probe.py /path/to/new-output

The checked-in harness preserves the executed probe logic, with portable paths,
temporary directory cleanup and a nonzero exit on failed observations. The
receipt identifies the actual executed original probe and raw output. This is
a scoped screening, not exhaustive assistive-technology or WCAG qualification.
No product was executed or installation qualified by this browser run.
