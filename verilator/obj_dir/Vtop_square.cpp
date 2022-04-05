// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop_square.h for the primary calling header

#include "Vtop_square.h"
#include "Vtop_square__Syms.h"

//==========

VL_CTOR_IMP(Vtop_square) {
    Vtop_square__Syms* __restrict vlSymsp = __VlSymsp = new Vtop_square__Syms(this, name());
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Reset internal values
    
    // Reset structure values
    _ctor_var_reset();
}

void Vtop_square::__Vconfigure(Vtop_square__Syms* vlSymsp, bool first) {
    if (0 && first) {}  // Prevent unused
    this->__VlSymsp = vlSymsp;
}

Vtop_square::~Vtop_square() {
    delete __VlSymsp; __VlSymsp=NULL;
}

void Vtop_square::eval() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vtop_square::eval\n"); );
    Vtop_square__Syms* __restrict vlSymsp = this->__VlSymsp;  // Setup global symbol table
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
#ifdef VL_DEBUG
    // Debug assertions
    _eval_debug_assertions();
#endif  // VL_DEBUG
    // Initialize
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) _eval_initial_loop(vlSymsp);
    // Evaluate till stable
    int __VclockLoop = 0;
    QData __Vchange = 1;
    do {
        VL_DEBUG_IF(VL_DBG_MSGF("+ Clock loop\n"););
        _eval(vlSymsp);
        if (VL_UNLIKELY(++__VclockLoop > 100)) {
            // About to fail, so enable debug to see what's not settling.
            // Note you must run make with OPT=-DVL_DEBUG for debug prints.
            int __Vsaved_debug = Verilated::debug();
            Verilated::debug(1);
            __Vchange = _change_request(vlSymsp);
            Verilated::debug(__Vsaved_debug);
            VL_FATAL_MT("../modules/display/top_square.v", 1, "",
                "Verilated model didn't converge\n"
                "- See DIDNOTCONVERGE in the Verilator manual");
        } else {
            __Vchange = _change_request(vlSymsp);
        }
    } while (VL_UNLIKELY(__Vchange));
}

void Vtop_square::_eval_initial_loop(Vtop_square__Syms* __restrict vlSymsp) {
    vlSymsp->__Vm_didInit = true;
    _eval_initial(vlSymsp);
    // Evaluate till stable
    int __VclockLoop = 0;
    QData __Vchange = 1;
    do {
        _eval_settle(vlSymsp);
        _eval(vlSymsp);
        if (VL_UNLIKELY(++__VclockLoop > 100)) {
            // About to fail, so enable debug to see what's not settling.
            // Note you must run make with OPT=-DVL_DEBUG for debug prints.
            int __Vsaved_debug = Verilated::debug();
            Verilated::debug(1);
            __Vchange = _change_request(vlSymsp);
            Verilated::debug(__Vsaved_debug);
            VL_FATAL_MT("../modules/display/top_square.v", 1, "",
                "Verilated model didn't DC converge\n"
                "- See DIDNOTCONVERGE in the Verilator manual");
        } else {
            __Vchange = _change_request(vlSymsp);
        }
    } while (VL_UNLIKELY(__Vchange));
}

VL_INLINE_OPT void Vtop_square::_sequent__TOP__1(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_sequent__TOP__1\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Variables
    SData/*9:0*/ __Vdly__top_square__DOT__sx;
    // Body
    __Vdly__top_square__DOT__sx = vlTOPp->top_square__DOT__sx;
    vlTOPp->sdl_b = (0xffU & ((((IData)(vlTOPp->top_square__DOT__square)
                                 ? 0xfU : 7U) << 4U) 
                              | ((IData)(vlTOPp->top_square__DOT__square)
                                  ? 0xfU : 7U)));
    vlTOPp->sdl_r = (0xffU & ((((IData)(vlTOPp->top_square__DOT__square)
                                 ? 0xfU : 1U) << 4U) 
                              | ((IData)(vlTOPp->top_square__DOT__square)
                                  ? 0xfU : 1U)));
    vlTOPp->sdl_g = (0xffU & ((((IData)(vlTOPp->top_square__DOT__square)
                                 ? 0xfU : 3U) << 4U) 
                              | ((IData)(vlTOPp->top_square__DOT__square)
                                  ? 0xfU : 3U)));
    vlTOPp->sdl_sy = vlTOPp->top_square__DOT__sy;
    vlTOPp->sdl_sx = vlTOPp->top_square__DOT__sx;
    vlTOPp->sdl_de = ((0x27fU >= (IData)(vlTOPp->top_square__DOT__sx)) 
                      & (0x1dfU >= (IData)(vlTOPp->top_square__DOT__sy)));
    if ((0x31fU == (IData)(vlTOPp->top_square__DOT__sx))) {
        vlTOPp->top_square__DOT__sy = ((0x20cU == (IData)(vlTOPp->top_square__DOT__sy))
                                        ? 0U : (0x3ffU 
                                                & ((IData)(1U) 
                                                   + (IData)(vlTOPp->top_square__DOT__sy))));
        __Vdly__top_square__DOT__sx = 0U;
    } else {
        __Vdly__top_square__DOT__sx = (0x3ffU & ((IData)(1U) 
                                                 + (IData)(vlTOPp->top_square__DOT__sx)));
    }
    if (vlTOPp->sim_rst) {
        vlTOPp->top_square__DOT__sy = 0U;
        __Vdly__top_square__DOT__sx = 0U;
    }
    vlTOPp->top_square__DOT__sx = __Vdly__top_square__DOT__sx;
    vlTOPp->top_square__DOT__square = (((0xdcU < (IData)(vlTOPp->top_square__DOT__sx)) 
                                        & (0x1a4U > (IData)(vlTOPp->top_square__DOT__sx))) 
                                       & ((0x8cU < (IData)(vlTOPp->top_square__DOT__sy)) 
                                          & (0x154U 
                                             > (IData)(vlTOPp->top_square__DOT__sy))));
}

void Vtop_square::_settle__TOP__2(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_settle__TOP__2\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Body
    vlTOPp->top_square__DOT__square = (((0xdcU < (IData)(vlTOPp->top_square__DOT__sx)) 
                                        & (0x1a4U > (IData)(vlTOPp->top_square__DOT__sx))) 
                                       & ((0x8cU < (IData)(vlTOPp->top_square__DOT__sy)) 
                                          & (0x154U 
                                             > (IData)(vlTOPp->top_square__DOT__sy))));
}

void Vtop_square::_eval(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_eval\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Body
    if (((IData)(vlTOPp->clk_pix) & (~ (IData)(vlTOPp->__Vclklast__TOP__clk_pix)))) {
        vlTOPp->_sequent__TOP__1(vlSymsp);
    }
    // Final
    vlTOPp->__Vclklast__TOP__clk_pix = vlTOPp->clk_pix;
}

void Vtop_square::_eval_initial(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_eval_initial\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Body
    vlTOPp->__Vclklast__TOP__clk_pix = vlTOPp->clk_pix;
}

void Vtop_square::final() {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::final\n"); );
    // Variables
    Vtop_square__Syms* __restrict vlSymsp = this->__VlSymsp;
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
}

void Vtop_square::_eval_settle(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_eval_settle\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Body
    vlTOPp->_settle__TOP__2(vlSymsp);
}

VL_INLINE_OPT QData Vtop_square::_change_request(Vtop_square__Syms* __restrict vlSymsp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_change_request\n"); );
    Vtop_square* __restrict vlTOPp VL_ATTR_UNUSED = vlSymsp->TOPp;
    // Body
    // Change detection
    QData __req = false;  // Logically a bool
    return __req;
}

#ifdef VL_DEBUG
void Vtop_square::_eval_debug_assertions() {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_eval_debug_assertions\n"); );
    // Body
    if (VL_UNLIKELY((clk_pix & 0xfeU))) {
        Verilated::overWidthError("clk_pix");}
    if (VL_UNLIKELY((sim_rst & 0xfeU))) {
        Verilated::overWidthError("sim_rst");}
}
#endif  // VL_DEBUG

void Vtop_square::_ctor_var_reset() {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop_square::_ctor_var_reset\n"); );
    // Body
    clk_pix = VL_RAND_RESET_I(1);
    sim_rst = VL_RAND_RESET_I(1);
    sdl_sx = VL_RAND_RESET_I(10);
    sdl_sy = VL_RAND_RESET_I(10);
    sdl_de = VL_RAND_RESET_I(1);
    sdl_r = VL_RAND_RESET_I(8);
    sdl_g = VL_RAND_RESET_I(8);
    sdl_b = VL_RAND_RESET_I(8);
    top_square__DOT__sx = VL_RAND_RESET_I(10);
    top_square__DOT__sy = VL_RAND_RESET_I(10);
    top_square__DOT__square = VL_RAND_RESET_I(1);
}
