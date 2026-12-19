package AceLiteCodec;

import CohIf::*;

// AMBA ACE-Lite IO-coherency snoop encodings mapped to L1 CohBus permissions.
typedef enum {
  AceReadNoSnoop     = 4'b0000,
  AceReadShared      = 4'b0001,
  AceReadClean       = 4'b0010,
  AceReadNotSharedDirty = 4'b0011,
  AceReadUnique      = 4'b0111,
  AceCleanUnique     = 4'b1011,
  AceMakeUnique      = 4'b1100
} AceArSnoop deriving (Bits, Eq, FShow);

typedef enum {
  AceWriteNoSnoop    = 3'b000,
  AceWriteLineUnique = 3'b001,
  AceWriteClean      = 3'b010,
  AceWriteBack       = 3'b011,
  AceEvict           = 3'b100
} AceAwSnoop deriving (Bits, Eq, FShow);

function CohAcquire#(aw, iw) aceLiteToAcquire(Bit#(aw) addr, Bit#(4) arsnoop, Bit#(iw) id);
  CohPerm target = case (arsnoop)
    4'b0001: PermBranch;
    4'b0010: PermBranch;
    4'b0011: PermTrunk;
    4'b0111: PermTip;
    4'b1011: PermTip;
    4'b1100: PermTip;
    default: PermNone;
  endcase;
  return CohAcquire { addr: addr, fromPerm: PermNone, toPerm: target, srcId: id, dirty: arsnoop == 4'b0011 };
endfunction

function CohRelease#(aw, dw, iw) aceLiteToRelease(Bit#(aw) addr, Bit#(3) awsnoop, Bit#(dw) data, Bit#(iw) id);
  Bool hasDat = (awsnoop == 3'b001) || (awsnoop == 3'b010) || (awsnoop == 3'b011);
  return CohRelease { addr: addr, fromPerm: PermTip, toPerm: PermNone, data: data, hasData: hasDat, srcId: id };
endfunction

function Bit#(4) acquireToAceArSnoop(CohAcquire#(aw, iw) a);
  return case (a.toPerm)
    PermBranch: 4'b0001;
    PermTrunk:  4'b0011;
    PermTip:    4'b0111;
    default:    4'b0000;
  endcase;
endfunction

endpackage
