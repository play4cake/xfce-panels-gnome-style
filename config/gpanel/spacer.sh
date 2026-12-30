#!/bin/bash
# EN: Invisible spacer that keeps the clock block in the exact screen centre.
# RU: Невидимый отступ, который держит блок часов точно по центру экрана.
echo "<txt><span foreground='#000000'>${1:-                                                   }</span></txt>"
