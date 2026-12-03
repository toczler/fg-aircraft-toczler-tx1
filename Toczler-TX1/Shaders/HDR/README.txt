Shader files from FlightGear next (FGData, branch next), GPL v2+ like FGData.

Models/Effects/cockpit-metall.eff contains a technique for the new renderer of FlightGear next (PBR with
normal and ORM texture). FlightGear 2024.1 does not use this technique, but looks for the shader files when
loading (same as with the Dash 8, Aircraft/DHC-8/Shaders/HDR). In next they come from its own FGData.
