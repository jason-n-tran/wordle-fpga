// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Primary design header
//
// This header should be included by all source files instantiating the design.
// The class here is then constructed to instantiate the design.
// See the Verilator manual for examples.

#ifndef _VTOP_SQUARE_H_
#define _VTOP_SQUARE_H_  // guard

#include "verilated.h"

//==========

class Vtop_square__Syms;

//----------

VL_MODULE(Vtop_square) {
  public:
    
    // PORTS
    // The application code writes and reads these signals to
    // propagate new values into/out from the Verilated model.
    VL_IN8(clk_pix,0,0);
    VL_IN8(sim_rst,0,0);
    VL_OUT8(sdl_de,0,0);
    VL_OUT8(sdl_r,7,0);
    VL_OUT8(sdl_g,7,0);
    VL_OUT8(sdl_b,7,0);
    VL_OUT16(sdl_sx,9,0);
    VL_OUT16(sdl_sy,9,0);
    
    // LOCAL SIGNALS
    // Internals; generally not touched by application code
    CData/*0:0*/ top_square__DOT__square;
    SData/*9:0*/ top_square__DOT__sx;
    SData/*9:0*/ top_square__DOT__sy;
    
    // LOCAL VARIABLES
    // Internals; generally not touched by application code
    CData/*0:0*/ __Vclklast__TOP__clk_pix;
    
    // INTERNAL VARIABLES
    // Internals; generally not touched by application code
    Vtop_square__Syms* __VlSymsp;  // Symbol table
    
    // CONSTRUCTORS
  private:
    VL_UNCOPYABLE(Vtop_square);  ///< Copying not allowed
  public:
    /// Construct the model; called by application code
    /// The special name  may be used to make a wrapper with a
    /// single model invisible with respect to DPI scope names.
    Vtop_square(const char* name = "TOP");
    /// Destroy the model; called (often implicitly) by application code
    ~Vtop_square();
    
    // API METHODS
    /// Evaluate the model.  Application must call when inputs change.
    void eval();
    /// Simulation complete, run final blocks.  Application must call on completion.
    void final();
    
    // INTERNAL METHODS
  private:
    static void _eval_initial_loop(Vtop_square__Syms* __restrict vlSymsp);
  public:
    void __Vconfigure(Vtop_square__Syms* symsp, bool first);
  private:
    static QData _change_request(Vtop_square__Syms* __restrict vlSymsp);
    void _ctor_var_reset() VL_ATTR_COLD;
  public:
    static void _eval(Vtop_square__Syms* __restrict vlSymsp);
  private:
#ifdef VL_DEBUG
    void _eval_debug_assertions();
#endif  // VL_DEBUG
  public:
    static void _eval_initial(Vtop_square__Syms* __restrict vlSymsp) VL_ATTR_COLD;
    static void _eval_settle(Vtop_square__Syms* __restrict vlSymsp) VL_ATTR_COLD;
    static void _sequent__TOP__1(Vtop_square__Syms* __restrict vlSymsp);
    static void _settle__TOP__2(Vtop_square__Syms* __restrict vlSymsp) VL_ATTR_COLD;
} VL_ATTR_ALIGNED(VL_CACHE_LINE_BYTES);

//----------


#endif  // guard
