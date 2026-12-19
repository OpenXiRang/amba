package ChiFlitCodec;

import CohIf::*;

typedef enum {
  ChiReadNoSnp     = 3'd0,
  ChiReadShared    = 3'd1,
  ChiReadUnique    = 3'd2,
  ChiMakeUnique    = 3'd3,
  ChiWriteBackFull = 3'd4,
  ChiWriteEvictFull = 3'd5,
  ChiCompDBIDResp  = 3'd6,
  ChiCompData      = 3'd7
} ChiOpcode deriving (Bits, Eq, FShow);

typedef struct {
  ChiOpcode opcode;
  Bit#(aw)  addr;
  Bit#(iw)  srcId;
  Bit#(8)   txnId;
} ChiReqFlit#(numeric type aw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  ChiOpcode opcode;
  Bit#(iw)  tgtId;
  Bit#(8)   txnId;
  Bit#(2)   respErr;
} ChiRspFlit#(numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  ChiOpcode opcode;
  Bit#(iw)  tgtId;
  Bit#(8)   txnId;
  Bit#(dw)  rdata;
  Bit#(2)   respErr;
} ChiDatFlit#(numeric type dw, numeric type iw) deriving (Bits, Eq, FShow);

function CohAcquire#(aw, iw) chiReqToAcquire(ChiReqFlit#(aw, iw) r);
  CohPerm perm = case (r.opcode)
    ChiReadShared: PermBranch;
    ChiReadUnique: PermTip;
    ChiMakeUnique: PermTip;
    default:       PermNone;
  endcase;
  return CohAcquire { addr: r.addr, fromPerm: PermNone, toPerm: perm, srcId: r.srcId, dirty: False };
endfunction

function ChiReqFlit#(aw, iw) acquireToChiReq(CohAcquire#(aw, iw) a, Bit#(8) tid);
  ChiOpcode op = case (a.toPerm)
    PermBranch: ChiReadShared;
    PermTrunk:  ChiReadUnique;
    PermTip:    ChiReadUnique;
    default:    ChiReadNoSnp;
  endcase;
  return ChiReqFlit { opcode: op, addr: a.addr, srcId: a.srcId, txnId: tid };
endfunction

function CohGrant#(dw, iw) chiDatToGrant(ChiDatFlit#(dw, iw) d);
  return CohGrant { toPerm: PermTip, data: d.rdata, hasData: True, sinkId: d.tgtId, err: d.respErr != 0 };
endfunction

function ChiDatFlit#(dw, iw) grantToChiDat(CohGrant#(dw, iw) g, Bit#(8) tid);
  return ChiDatFlit { opcode: ChiCompData, tgtId: g.sinkId, txnId: tid, rdata: g.data, respErr: g.err ? 2 : 0 };
endfunction

endpackage
