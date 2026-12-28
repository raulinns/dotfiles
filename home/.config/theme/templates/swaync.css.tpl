* {
    font-family: "JetBrainsMono Nerd Font";
    font-size: 13px;
}

.notification-row { outline: none; }

.notification, .control-center {
    background: rgba({{bg:rgb}}, 0.98);
    border: 2px solid {{#border}};
    border-radius: 12px;
    color: {{#fg}};
}

.notification { margin: 6px 8px; padding: 4px; }
.notification.critical { border-color: {{#red}}; }
.summary { color: {{#accent}}; font-weight: bold; }
.body { color: {{#fg_dark}}; }
.time { color: {{#comment}}; }

.control-center { margin: 8px; padding: 8px; }
.widget-title { color: {{#fg}}; font-weight: bold; margin: 8px; }
.widget-title > button, .widget-dnd > switch {
    background: {{#surface2}}; border-radius: 8px; color: {{#fg}}; border: none;
}
.widget-dnd > switch:checked { background: {{#accent}}; }
.widget-dnd > switch slider { background: {{#fg}}; border-radius: 8px; }

/* ---- Control-centre widgets ---- */
.widget-buttons-grid { margin: 6px 8px; padding: 0; background: transparent; }
.widget-buttons-grid > flowbox > flowboxchild > button {
    background: {{#surface2}};
    color: {{#fg}};
    border: none;
    border-radius: 10px;
    margin: 3px;
    padding: 10px 0;
    font-size: 16px;
}
.widget-buttons-grid > flowbox > flowboxchild > button:hover { background: {{#border}}; }
.widget-buttons-grid > flowbox > flowboxchild > button:checked,
.widget-buttons-grid > flowbox > flowboxchild > button.toggle:checked {
    background: {{#accent}};
    color: {{#on_accent}};
}

.widget-volume, .widget-backlight {
    background: {{#surface}};
    border-radius: 10px;
    margin: 4px 8px;
    padding: 8px 12px;
    color: {{#fg}};
}
.widget-volume label, .widget-backlight label { font-size: 16px; color: {{#accent}}; }
scale trough { background: {{#surface2}}; min-height: 6px; border-radius: 6px; }
scale highlight { background: {{#accent}}; border-radius: 6px; }
scale slider { background: {{#fg}}; min-width: 14px; min-height: 14px; margin: -5px 0; border-radius: 50%; border: none; box-shadow: none; }

.widget-mpris { margin: 4px 8px; }
.widget-mpris-player { background: {{#surface}}; border-radius: 10px; padding: 8px; }
.widget-mpris-title { color: {{#fg}}; font-weight: bold; font-size: 14px; }
.widget-mpris-subtitle { color: {{#comment}}; font-size: 12px; }
.widget-mpris button { background: transparent; color: {{#fg}}; border: none; border-radius: 8px; }
.widget-mpris button:hover { background: {{#surface2}}; color: {{#accent}}; }
