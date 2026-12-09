# Privacy

WhatsShare processes a single selected photo locally. It does not use a server, analytics, telemetry, contact access, WhatsApp credentials, clipboard history or Accessibility automation. It does not select recipients or press Send. WhatsApp's own processing and transmission are outside this utility's control.

ImageIO creates an orientation-correct JPEG up to 4096 pixels on the longest edge at compression quality 0.92. Source metadata is not copied, so this is not original-quality or original-file transfer. The Photos original is unchanged.

The extension keeps a UUID-named prepared JPEG in its sandbox cache after a successful opening request so WhatsApp can read it. A later share removes files older than 24 hours. This is opportunistic cleanup, not a guaranteed 24-hour deletion deadline; inactivity, termination or cleanup failure can leave files longer. Failed operations attempt to remove their output. WhatsApp may retain its own copy or preview. No attachment paths, phone numbers, recipients or photo contents are logged by product code.

The selected item is supplied by the source application's share provider; WhatsShare does not request access to the whole Photos library, Contacts, Full Disk Access or Accessibility. The system may still ask to enable the extension or approve opening the app.
