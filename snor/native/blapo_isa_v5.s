
# __CLANG_OFFLOAD_BUNDLE____START__ hip-amdgcn-amd-amdhsa--gfx1100
	.amdgcn_target "amdgcn-amd-amdhsa--gfx1100"
	.amdhsa_code_object_version 6
	.text
	.protected	_Z14blapo_rg_resetPfi   ; -- Begin function _Z14blapo_rg_resetPfi
	.globl	_Z14blapo_rg_resetPfi
	.p2align	8
	.type	_Z14blapo_rg_resetPfi,@function
_Z14blapo_rg_resetPfi:                  ; @_Z14blapo_rg_resetPfi
; %bb.0:
	s_load_b32 s2, s[0:1], 0x8
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e32 vcc_lo, s2, v0
	s_and_saveexec_b32 s2, vcc_lo
	s_cbranch_execz .LBB0_2
; %bb.1:
	s_load_b64 s[0:1], s[0:1], 0x0
	v_dual_mov_b32 v1, 0 :: v_dual_lshlrev_b32 v0, 2, v0
	s_waitcnt lgkmcnt(0)
	global_store_b32 v0, v1, s[0:1]
.LBB0_2:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z14blapo_rg_resetPfi
		.amdhsa_group_segment_fixed_size 0
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 12
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 2
		.amdhsa_next_free_sgpr 3
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 1
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end0:
	.size	_Z14blapo_rg_resetPfi, .Lfunc_end0-_Z14blapo_rg_resetPfi
                                        ; -- End function
	.set _Z14blapo_rg_resetPfi.num_vgpr, 2
	.set _Z14blapo_rg_resetPfi.num_agpr, 0
	.set _Z14blapo_rg_resetPfi.numbered_sgpr, 3
	.set _Z14blapo_rg_resetPfi.private_seg_size, 0
	.set _Z14blapo_rg_resetPfi.uses_vcc, 1
	.set _Z14blapo_rg_resetPfi.uses_flat_scratch, 0
	.set _Z14blapo_rg_resetPfi.has_dyn_sized_stack, 0
	.set _Z14blapo_rg_resetPfi.has_recursion, 0
	.set _Z14blapo_rg_resetPfi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 56
; TotalNumSgprs: 5
; NumVgprs: 2
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 0 bytes/workgroup (compile time only)
; SGPRBlocks: 0
; VGPRBlocks: 0
; NumSGPRsForWavesPerEU: 5
; NumVGPRsForWavesPerEU: 2
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z13blapo_rg_tilePKxPKiiPfi ; -- Begin function _Z13blapo_rg_tilePKxPKiiPfi
	.globl	_Z13blapo_rg_tilePKxPKiiPfi
	.p2align	8
	.type	_Z13blapo_rg_tilePKxPKiiPfi,@function
_Z13blapo_rg_tilePKxPKiiPfi:            ; @_Z13blapo_rg_tilePKxPKiiPfi
; %bb.0:
	s_load_b32 s10, s[0:1], 0x10
	v_mov_b32_e32 v8, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v7, v8
	v_mov_b32_e32 v6, v8
	v_mov_b32_e32 v5, v8
	v_mov_b32_e32 v4, v8
	v_mov_b32_e32 v3, v8
	v_mov_b32_e32 v2, v8
	v_mov_b32_e32 v1, v8
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s10
	s_cbranch_scc1 .LBB1_17
; %bb.1:
	s_clause 0x1
	s_load_b128 s[4:7], s[0:1], 0x0
	s_load_b32 s11, s[0:1], 0x28
	v_dual_mov_b32 v1, 0 :: v_dual_lshlrev_b32 v14, 2, v0
	s_delay_alu instid0(VALU_DEP_1)
	v_dual_mov_b32 v2, v1 :: v_dual_lshlrev_b32 v13, 1, v0
	v_mov_b32_e32 v3, v1
	v_mov_b32_e32 v4, v1
	v_mov_b32_e32 v5, v1
	v_mov_b32_e32 v6, v1
	v_mov_b32_e32 v7, v1
	v_mov_b32_e32 v8, v1
	s_branch .LBB1_4
.LBB1_2:                                ;   in Loop: Header=BB1_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s3
.LBB1_3:                                ;   in Loop: Header=BB1_4 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s13
	s_mov_b32 m0, s12
	s_cmp_lt_u32 s12, 8
	v_movrels_b32_e32 v9, v1
	v_dual_mov_b32 v23, v8 :: v_dual_mov_b32 v22, v7
	v_dual_mov_b32 v17, v2 :: v_dual_mov_b32 v16, v1
	s_cselect_b32 vcc_lo, -1, 0
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_add_f32_e32 v9, v9, v15
	v_dual_mov_b32 v21, v6 :: v_dual_mov_b32 v20, v5
	v_dual_mov_b32 v19, v4 :: v_dual_mov_b32 v18, v3
	v_movreld_b32_e32 v16, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_dual_cndmask_b32 v1, v1, v16 :: v_dual_cndmask_b32 v4, v4, v19
	v_dual_cndmask_b32 v2, v2, v17 :: v_dual_cndmask_b32 v3, v3, v18
	v_dual_cndmask_b32 v6, v6, v21 :: v_dual_cndmask_b32 v5, v5, v20
	v_dual_cndmask_b32 v8, v8, v23 :: v_dual_cndmask_b32 v7, v7, v22
	s_add_i32 s15, s11, s15
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s15, s10
	s_cbranch_scc1 .LBB1_17
.LBB1_4:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_7 Depth 2
	s_mul_i32 s2, s15, 6
	v_mov_b32_e32 v15, 0
	s_ashr_i32 s3, s2, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[8:9], s[2:3], 2
	s_waitcnt lgkmcnt(0)
	s_add_u32 s12, s6, s8
	s_addc_u32 s13, s7, s9
	s_clause 0x1
	s_load_b64 s[8:9], s[12:13], 0x0
	s_load_b32 s12, s[12:13], 0x14
	s_mov_b32 s13, exec_lo
	s_waitcnt lgkmcnt(0)
	v_cmpx_gt_i32_e64 s8, v0
	s_cbranch_execz .LBB1_3
; %bb.5:                                ;   in Loop: Header=BB1_4 Depth=1
	s_lshl_b64 s[2:3], s[2:3], 3
	v_dual_mov_b32 v15, 0 :: v_dual_mov_b32 v16, v0
	s_add_u32 s2, s4, s2
	s_addc_u32 s3, s5, s3
	s_load_b64 s[2:3], s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v9, s14, s2, v13
	v_add_co_u32 v11, s2, s2, v14
	v_add_co_ci_u32_e64 v10, null, s3, 0, s14
	v_add_co_ci_u32_e64 v12, null, s3, 0, s2
	s_mov_b32 s3, 0
	s_branch .LBB1_7
.LBB1_6:                                ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_dual_fmac_f32 v15, v17, v17 :: v_dual_add_nc_u32 v16, 0x100, v16
	v_add_co_u32 v9, vcc_lo, 0x200, v9
	v_add_co_ci_u32_e64 v10, null, 0, v10, vcc_lo
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_cmp_le_i32_e32 vcc_lo, s8, v16
	v_add_co_u32 v11, s2, 0x400, v11
	v_add_co_ci_u32_e64 v12, null, 0, v12, s2
	s_or_b32 s3, vcc_lo, s3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s3
	s_cbranch_execz .LBB1_2
.LBB1_7:                                ;   Parent Loop BB1_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_mov_b32 s16, -1
	s_mov_b32 s2, 0
	s_cmp_lt_i32 s9, 1
	s_mov_b32 s14, 0
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB1_11
; %bb.8:                                ;   in Loop: Header=BB1_7 Depth=2
	s_and_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB1_14
.LBB1_9:                                ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s14
	s_cbranch_vccz .LBB1_15
.LBB1_10:                               ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s2
	s_cbranch_vccnz .LBB1_6
	s_branch .LBB1_16
.LBB1_11:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_eq_u32 s9, 1
	s_mov_b32 s14, -1
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB1_13
; %bb.12:                               ;   in Loop: Header=BB1_7 Depth=2
	flat_load_u16 v17, v[9:10]
	s_mov_b32 s14, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v17, 16, v17
.LBB1_13:                               ;   in Loop: Header=BB1_7 Depth=2
	s_branch .LBB1_9
.LBB1_14:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_lg_u32 s9, 0
	s_mov_b32 s2, -1
	s_cselect_b32 s14, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s14
	s_cbranch_vccnz .LBB1_10
.LBB1_15:                               ;   in Loop: Header=BB1_7 Depth=2
	flat_load_u16 v17, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v17, v17
	s_cbranch_execnz .LBB1_6
.LBB1_16:                               ;   in Loop: Header=BB1_7 Depth=2
	flat_load_b32 v17, v[11:12]
	s_branch .LBB1_6
.LBB1_17:
	s_load_b32 s14, s[0:1], 0x20
	s_waitcnt lgkmcnt(0)
	s_cmp_lt_i32 s14, 1
	s_cbranch_scc1 .LBB1_40
; %bb.18:
	s_load_b64 s[8:9], s[0:1], 0x18
	v_cmp_gt_u32_e64 s0, 64, v0
	v_cmp_gt_u32_e64 s1, 32, v0
	v_cmp_gt_u32_e64 s2, 16, v0
	v_cmp_gt_u32_e64 s3, 8, v0
	v_cmp_gt_u32_e64 s4, 4, v0
	v_cmp_gt_u32_e64 s5, 2, v0
	v_cmp_eq_u32_e64 s6, 0, v0
	v_mov_b32_e32 v11, 0
	s_mov_b32 s11, 0
	v_cmp_gt_u32_e32 vcc_lo, 0x80, v0
	s_mov_b32 s10, s11
	s_branch .LBB1_20
.LBB1_19:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s16
	s_add_i32 s10, s10, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s10, s14
	s_cbranch_scc1 .LBB1_40
.LBB1_20:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_39 Depth 2
	s_mov_b32 m0, s10
	s_lshl_b32 s15, s10, 10
	v_movrels_b32_e32 v10, v1
	v_lshl_add_u32 v9, v0, 2, s15
	ds_store_b32 v9, v10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB1_22
; %bb.21:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_22:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB1_24
; %bb.23:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_24:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB1_26
; %bb.25:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_26:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB1_28
; %bb.27:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_28:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB1_30
; %bb.29:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_30:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB1_32
; %bb.31:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_32:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB1_34
; %bb.33:                               ;   in Loop: Header=BB1_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB1_34:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB1_36
; %bb.35:                               ;   in Loop: Header=BB1_20 Depth=1
	v_mov_b32_e32 v10, s15
	ds_load_b32 v10, v10 offset:4
	ds_load_b32 v12, v9
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v12
	ds_store_b32 v9, v10
.LBB1_36:                               ;   in Loop: Header=BB1_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s16, s6
	s_cbranch_execz .LBB1_19
; %bb.37:                               ;   in Loop: Header=BB1_20 Depth=1
	s_mov_b32 s17, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v9, s17, 0
	v_cmp_eq_u32_e64 s7, 0, v9
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB1_19
; %bb.38:                               ;   in Loop: Header=BB1_20 Depth=1
	s_lshl_b64 s[12:13], s[10:11], 2
	v_mov_b32_e32 v9, s15
	s_add_u32 s12, s8, s12
	s_addc_u32 s13, s9, s13
	s_bcnt1_i32_b32 s7, s17
	global_load_b32 v10, v11, s[12:13]
	ds_load_b32 v9, v9
	v_cvt_f32_ubyte0_e32 v12, s7
	s_mov_b32 s15, 0
	s_waitcnt lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v12, v9, v12
.LBB1_39:                               ;   Parent Loop BB1_20 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v9, v10, v12
	global_atomic_cmpswap_b32 v9, v11, v[9:10], s[12:13] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v9, v10
	v_mov_b32_e32 v10, v9
	s_or_b32 s15, s7, s15
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s15
	s_cbranch_execnz .LBB1_39
	s_branch .LBB1_19
.LBB1_40:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z13blapo_rg_tilePKxPKiiPfi
		.amdhsa_group_segment_fixed_size 8192
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 296
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 24
		.amdhsa_next_free_sgpr 18
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 11
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end1:
	.size	_Z13blapo_rg_tilePKxPKiiPfi, .Lfunc_end1-_Z13blapo_rg_tilePKxPKiiPfi
                                        ; -- End function
	.set _Z13blapo_rg_tilePKxPKiiPfi.num_vgpr, 24
	.set _Z13blapo_rg_tilePKxPKiiPfi.num_agpr, 0
	.set _Z13blapo_rg_tilePKxPKiiPfi.numbered_sgpr, 18
	.set _Z13blapo_rg_tilePKxPKiiPfi.private_seg_size, 0
	.set _Z13blapo_rg_tilePKxPKiiPfi.uses_vcc, 1
	.set _Z13blapo_rg_tilePKxPKiiPfi.uses_flat_scratch, 0
	.set _Z13blapo_rg_tilePKxPKiiPfi.has_dyn_sized_stack, 0
	.set _Z13blapo_rg_tilePKxPKiiPfi.has_recursion, 0
	.set _Z13blapo_rg_tilePKxPKiiPfi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 1380
; TotalNumSgprs: 20
; NumVgprs: 24
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 8192 bytes/workgroup (compile time only)
; SGPRBlocks: 2
; VGPRBlocks: 2
; NumSGPRsForWavesPerEU: 20
; NumVGPRsForWavesPerEU: 24
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z14blapo_rg_finalPKfS0_S0_Pfi ; -- Begin function _Z14blapo_rg_finalPKfS0_S0_Pfi
	.globl	_Z14blapo_rg_finalPKfS0_S0_Pfi
	.p2align	8
	.type	_Z14blapo_rg_finalPKfS0_S0_Pfi,@function
_Z14blapo_rg_finalPKfS0_S0_Pfi:         ; @_Z14blapo_rg_finalPKfS0_S0_Pfi
; %bb.0:
	s_load_b32 s2, s[0:1], 0x20
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e32 vcc_lo, s2, v0
	s_and_saveexec_b32 s2, vcc_lo
	s_cbranch_execz .LBB2_2
; %bb.1:
	s_load_b256 s[0:7], s[0:1], 0x0
	v_lshlrev_b32_e32 v1, 2, v0
	v_mul_u32_u24_e32 v0, 24, v0
	s_waitcnt lgkmcnt(0)
	s_clause 0x1
	global_load_b32 v2, v1, s[2:3]
	global_load_b32 v3, v1, s[0:1]
	s_waitcnt vmcnt(1)
	v_max_f32_e32 v2, v2, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_max_f32_e32 v2, 1.0, v2
	s_waitcnt vmcnt(0)
	v_div_scale_f32 v4, null, v2, v2, v3
	v_div_scale_f32 v7, vcc_lo, v3, v2, v3
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v5, v4
	s_waitcnt_depctr 0xfff
	v_fma_f32 v6, -v4, v5, 1.0
	v_dual_fmac_f32 v5, v6, v5 :: v_dual_lshlrev_b32 v0, 2, v0
	global_load_b32 v0, v0, s[4:5] offset:72
	v_mul_f32_e32 v6, v7, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v8, -v4, v6, v7
	v_fmac_f32_e32 v6, v8, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v4, -v4, v6, v7
	v_div_fmas_f32 v4, v4, v5, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v2, v4, v2, v3
	s_waitcnt vmcnt(0)
	v_add_f32_e32 v0, v0, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v0, 0, v0
	v_mul_f32_e32 v2, 0x4f800000, v0
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v0, v0, v2, vcc_lo
	v_sqrt_f32_e32 v2, v0
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v3, -1, v2
	v_add_nc_u32_e32 v4, 1, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v5, -v3, v2, v0
	v_fma_f32 v6, -v4, v2, v0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s0, 0, v5
	v_cndmask_b32_e64 v2, v2, v3, s0
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_lt_f32_e64 s0, 0, v6
	v_cndmask_b32_e64 v2, v2, v4, s0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, 0x37800000, v2
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v0, 0x260
	s_delay_alu instid0(VALU_DEP_2)
	v_cndmask_b32_e32 v0, v2, v0, vcc_lo
	global_store_b32 v1, v0, s[6:7]
.LBB2_2:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z14blapo_rg_finalPKfS0_S0_Pfi
		.amdhsa_group_segment_fixed_size 0
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 36
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 9
		.amdhsa_next_free_sgpr 8
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 3
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end2:
	.size	_Z14blapo_rg_finalPKfS0_S0_Pfi, .Lfunc_end2-_Z14blapo_rg_finalPKfS0_S0_Pfi
                                        ; -- End function
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.num_vgpr, 9
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.num_agpr, 0
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.numbered_sgpr, 8
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.private_seg_size, 0
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.uses_vcc, 1
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.uses_flat_scratch, 0
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.has_dyn_sized_stack, 0
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.has_recursion, 0
	.set _Z14blapo_rg_finalPKfS0_S0_Pfi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 352
; TotalNumSgprs: 10
; NumVgprs: 9
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 0 bytes/workgroup (compile time only)
; SGPRBlocks: 1
; VGPRBlocks: 1
; NumSGPRsForWavesPerEU: 10
; NumVGPRsForWavesPerEU: 9
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii ; -- Begin function _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
	.globl	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
	.p2align	8
	.type	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii,@function
_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii: ; @_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
; %bb.0:
	s_load_b64 s[24:25], s[0:1], 0x40
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s25
	s_cbranch_scc1 .LBB3_135
; %bb.1:
	s_mov_b32 s10, s15
	s_clause 0x4
	s_load_b32 s37, s[0:1], 0x10
	s_load_b128 s[20:23], s[0:1], 0x0
	s_load_b256 s[12:19], s[0:1], 0x18
	s_load_b64 s[28:29], s[0:1], 0x38
	s_load_b32 s33, s[0:1], 0x48
	v_dual_mov_b32 v33, 0 :: v_dual_lshlrev_b32 v28, 2, v0
	v_cmp_eq_u32_e64 s2, 0, v0
	v_cmp_gt_u32_e64 s3, 0x80, v0
	v_cmp_gt_u32_e64 s4, 64, v0
	v_cmp_gt_u32_e64 s5, 32, v0
	v_cmp_gt_u32_e64 s0, 16, v0
	v_cmp_gt_u32_e64 s1, 8, v0
	v_cmp_gt_u32_e64 s6, 4, v0
	v_cmp_gt_u32_e64 s7, 2, v0
	v_or_b32_e32 v29, 0x1000, v28
	v_add_nc_u32_e32 v30, 0x800, v28
	v_dual_mov_b32 v34, -1.0 :: v_dual_add_nc_u32 v31, 0xc00, v28
	v_add_nc_u32_e32 v32, 0x400, v28
	s_mov_b32 s27, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s37, 1
                                        ; implicit-def: $vgpr36
                                        ; implicit-def: $vgpr38
                                        ; implicit-def: $vgpr35
                                        ; implicit-def: $vgpr37
	s_cselect_b32 s36, -1, 0
	s_add_i32 s37, s37, -1
	s_cmp_lg_u32 s24, 0
	s_cselect_b32 s24, -1, 0
	s_add_u32 s38, s22, 16
	s_addc_u32 s39, s23, 0
	s_branch .LBB3_4
.LBB3_2:                                ;   in Loop: Header=BB3_4 Depth=1
	s_add_i32 s30, s10, s25
	v_mov_b32_e32 v1, s8
	s_ashr_i32 s31, s30, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[30:31], s[30:31], 1
	s_add_u32 s8, s28, s30
	s_addc_u32 s9, s29, s31
	global_store_d16_hi_b16 v33, v1, s[8:9]
.LBB3_3:                                ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s41
	s_add_i32 s10, s10, s33
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_cmp_ge_i32 s10, s25
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB3_135
.LBB3_4:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_6 Depth 2
                                        ;     Child Loop BB3_18 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s36
	s_mov_b32 s26, s27
	s_cbranch_vccnz .LBB3_8
; %bb.5:                                ;   in Loop: Header=BB3_4 Depth=1
	s_mov_b32 s8, 0
	s_mov_b32 s9, s37
.LBB3_6:                                ;   Parent Loop BB3_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s11, s8, s9
	s_add_i32 s11, s11, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s11, s11, 1
	s_mul_i32 s26, s11, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[30:31], s[26:27], 2
	s_add_u32 s30, s38, s30
	s_addc_u32 s31, s39, s31
	global_load_b32 v1, v33, s[30:31]
	s_add_i32 s30, s11, -1
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s26, v1
	s_cmp_gt_i32 s26, s10
	s_cselect_b32 s9, s30, s9
	s_cselect_b32 s8, s8, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s8, s9
	s_cbranch_scc1 .LBB3_6
; %bb.7:                                ;   in Loop: Header=BB3_4 Depth=1
	s_mul_i32 s26, s8, 6
.LBB3_8:                                ;   in Loop: Header=BB3_4 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[8:9], s[26:27], 2
	s_add_u32 s8, s22, s8
	s_addc_u32 s9, s23, s9
	s_lshl_b64 s[30:31], s[26:27], 3
	global_load_b64 v[26:27], v33, s[8:9] offset:16
	s_add_u32 s34, s20, s30
	s_addc_u32 s35, s21, s31
	s_clause 0x1
	global_load_b128 v[13:16], v33, s[34:35] offset:16
	global_load_b128 v[17:20], v33, s[34:35]
	s_waitcnt vmcnt(2)
	v_readfirstlane_b32 s40, v27
	s_mul_i32 s30, s40, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s31, s30, 31
	s_lshl_b64 s[30:31], s[30:31], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s30, s12, s30
	s_addc_u32 s31, s13, s31
	s_ashr_i32 s41, s40, 31
	s_clause 0x2
	global_load_b64 v[24:25], v33, s[34:35] offset:32
	global_load_b128 v[9:12], v33, s[30:31] offset:4
	global_load_b96 v[21:23], v33, s[8:9]
	s_lshl_b64 s[8:9], s[40:41], 2
	global_load_b128 v[1:4], v33, s[30:31] offset:44
	s_add_u32 s40, s14, s8
	s_addc_u32 s41, s15, s9
	s_clause 0x2
	global_load_b32 v39, v33, s[30:31] offset:20
	global_load_b128 v[5:8], v33, s[30:31] offset:28
	global_load_b32 v27, v33, s[40:41]
	s_waitcnt vmcnt(4)
	v_readfirstlane_b32 s26, v21
	v_readfirstlane_b32 s41, v22
	v_readfirstlane_b32 s40, v23
	s_and_saveexec_b32 s42, s2
	s_cbranch_execz .LBB3_14
; %bb.9:                                ;   in Loop: Header=BB3_4 Depth=1
	s_ashr_i32 s11, s10, 31
	s_waitcnt vmcnt(2)
	v_max_f32_e32 v42, v39, v39
	s_lshl_b64 s[46:47], s[10:11], 1
	s_lshl_b64 s[44:45], s[10:11], 2
	v_add_co_u32 v21, vcc_lo, v15, s46
	s_add_u32 s46, s16, s8
	v_add_co_ci_u32_e64 v22, null, s47, v16, vcc_lo
	s_addc_u32 s47, s17, s9
	s_add_u32 s8, s18, s8
	s_addc_u32 s9, s19, s9
	s_clause 0x1
	global_load_b32 v35, v33, s[46:47]
	global_load_b32 v40, v33, s[8:9]
	v_add_co_u32 v36, vcc_lo, v13, s44
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_4) | instid1(VALU_DEP_1)
	v_add_co_ci_u32_e64 v37, null, s45, v14, vcc_lo
	flat_load_u16 v41, v[21:22]
	flat_load_b32 v36, v[36:37]
	global_load_b96 v[21:23], v33, s[30:31] offset:60
	v_add_co_u32 v37, vcc_lo, v24, s44
	v_add_co_ci_u32_e64 v38, null, s45, v25, vcc_lo
	s_waitcnt vmcnt(6)
	v_dual_max_f32 v4, v4, v4 :: v_dual_max_f32 v7, v7, v7
	flat_load_b32 v37, v[37:38]
	s_waitcnt vmcnt(5)
	v_max_f32_e32 v38, v35, v35
	s_waitcnt vmcnt(4)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_dual_max_f32 v40, v40, v40 :: v_dual_max_f32 v43, v38, v42
	s_waitcnt vmcnt(3) lgkmcnt(2)
	v_lshlrev_b32_e32 v38, 16, v41
	v_max_f32_e32 v40, v40, v42
	s_waitcnt vmcnt(2) lgkmcnt(1)
	v_div_scale_f32 v41, null, v43, v43, v36
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_3)
	v_div_scale_f32 v42, null, v40, v40, v38
	v_div_scale_f32 v48, vcc_lo, v36, v43, v36
	v_rcp_f32_e32 v44, v41
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_3) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v45, v42
	s_waitcnt_depctr 0xfff
	v_fma_f32 v46, -v41, v44, 1.0
	v_fma_f32 v47, -v42, v45, 1.0
	v_dual_fmac_f32 v45, v47, v45 :: v_dual_fmac_f32 v44, v46, v44
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v47, v48, v44
	v_fma_f32 v50, -v41, v47, v48
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_fmac_f32_e32 v47, v50, v44
	v_div_scale_f32 v46, s8, v38, v40, v38
	v_fma_f32 v41, -v41, v47, v48
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v49, v46, v45
	v_fma_f32 v51, -v42, v49, v46
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_fmac_f32_e32 v49, v51, v45
	v_div_fmas_f32 v41, v41, v44, v47
	s_mov_b32 vcc_lo, s8
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v42, -v42, v49, v46
	v_div_fixup_f32 v41, v41, v43, v36
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v42, v42, v45, v49
	v_div_fixup_f32 v40, v42, v40, v38
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_f32_e32 v40, v11, v40
	v_dual_add_f32 v41, v11, v41 :: v_dual_max_f32 v40, 0, v40
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v41, 0, v41
	v_dual_mul_f32 v43, 0x4f800000, v40 :: v_dual_mul_f32 v42, 0x4f800000, v41
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v41
	v_cmp_gt_f32_e64 s8, 0xf800000, v40
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cndmask_b32_e32 v41, v41, v42, vcc_lo
	v_cndmask_b32_e64 v40, v40, v43, s8
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_sqrt_f32_e32 v42, v41
	v_sqrt_f32_e32 v43, v40
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v44, -1, v42
	v_add_nc_u32_e32 v45, -1, v43
	v_add_nc_u32_e32 v46, 1, v42
	v_add_nc_u32_e32 v47, 1, v43
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_fma_f32 v48, -v44, v42, v41
	v_fma_f32 v49, -v45, v43, v40
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_fma_f32 v50, -v46, v42, v41
	v_fma_f32 v51, -v47, v43, v40
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s9, 0, v48
	v_cndmask_b32_e64 v42, v42, v44, s9
	v_cmp_ge_f32_e64 s9, 0, v49
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v43, v43, v45, s9
	v_cmp_lt_f32_e64 s9, 0, v50
	v_cndmask_b32_e64 v42, v42, v46, s9
	v_cmp_lt_f32_e64 s9, 0, v51
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v44, 0x37800000, v42
	v_cndmask_b32_e64 v43, v43, v47, s9
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_cndmask_b32 v42, v42, v44 :: v_dual_mul_f32 v45, 0x37800000, v43
	v_cmp_class_f32_e64 vcc_lo, v41, 0x260
	v_mul_f32_e32 v44, v8, v27
	v_cndmask_b32_e64 v43, v43, v45, s8
	s_delay_alu instid0(VALU_DEP_4) | instskip(SKIP_4) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v41, v42, v41, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v40, 0x260
	s_waitcnt vmcnt(1)
	v_dual_max_f32 v42, v7, v44 :: v_dual_mul_f32 v21, v21, v41
	v_cndmask_b32_e32 v40, v43, v40, vcc_lo
	v_mul_f32_e32 v22, v22, v40
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_max_f32_e32 v40, v37, v37
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max3_f32 v22, v21, v22, v42
	v_dual_max_f32 v21, v40, v7 :: v_dual_min_f32 v22, v22, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_cmp_ngt_f32_e32 vcc_lo, v22, v21
	v_max_f32_e32 v40, v22, v22
                                        ; implicit-def: $vgpr22
	s_and_saveexec_b32 s8, vcc_lo
	s_xor_b32 s8, exec_lo, s8
; %bb.10:                               ;   in Loop: Header=BB3_4 Depth=1
	v_sub_f32_e32 v22, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v21, v22, v21
	v_max_f32_e32 v22, v40, v21
                                        ; implicit-def: $vgpr21
                                        ; implicit-def: $vgpr40
; %bb.11:                               ;   in Loop: Header=BB3_4 Depth=1
	s_and_not1_saveexec_b32 s8, s8
; %bb.12:                               ;   in Loop: Header=BB3_4 Depth=1
	v_add_f32_e32 v3, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, v3, v21
	v_min_f32_e32 v22, v40, v3
; %bb.13:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v3, v22, v22
	v_maxmin_f32 v22, v3, v7, v4
	ds_store_b64 v33, v[22:23] offset:5120
.LBB3_14:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s42
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v23, v33 offset:5120
	v_sub_nc_u32_e32 v3, s10, v26
	v_dual_mov_b32 v43, 0 :: v_dual_mov_b32 v42, 0
	v_dual_mov_b32 v41, 0 :: v_dual_mov_b32 v40, 0
	s_delay_alu instid0(VALU_DEP_3)
	v_mul_lo_u32 v7, s40, v3
	v_mov_b32_e32 v26, 0
	s_mov_b32 s9, exec_lo
	v_cmpx_gt_i32_e64 s40, v0
	s_cbranch_execz .LBB3_40
; %bb.15:                               ;   in Loop: Header=BB3_4 Depth=1
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_3) | instid1(VALU_DEP_3)
	v_dual_mov_b32 v42, 0 :: v_dual_add_nc_u32 v21, v0, v7
	v_dual_mov_b32 v43, 0 :: v_dual_mov_b32 v40, 0
	s_waitcnt lgkmcnt(0)
	v_max_f32_e64 v44, -v23, -v23
	v_ashrrev_i32_e32 v22, 31, v21
	v_dual_max_f32 v45, v23, v23 :: v_dual_mov_b32 v26, 0
	v_dual_mov_b32 v41, 0 :: v_dual_mov_b32 v46, v0
	s_delay_alu instid0(VALU_DEP_3)
	v_lshlrev_b64 v[3:4], 1, v[21:22]
	v_lshlrev_b64 v[21:22], 2, v[21:22]
	s_mov_b32 s11, 0
	s_branch .LBB3_18
.LBB3_16:                               ;   in Loop: Header=BB3_18 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_max_f32 v49, v47, v47 :: v_dual_and_b32 v50, 0x7fffffff, v48
	v_cmp_gt_f32_e64 s42, |v47|, v23
	v_fmac_f32_e32 v42, v47, v47
	v_maxmin_f32 v49, v49, v44, v45
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v50
	v_cndmask_b32_e64 v51, 0, 1.0, s42
	v_cmp_class_f32_e64 s42, v47, 0x1f8
	v_add_f32_e32 v47, 1.0, v26
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_dual_fmac_f32 v43, v49, v49 :: v_dual_add_f32 v40, v40, v51
	s_and_b32 vcc_lo, s42, vcc_lo
	v_dual_fmac_f32 v41, v48, v48 :: v_dual_cndmask_b32 v26, v47, v26
.LBB3_17:                               ;   in Loop: Header=BB3_18 Depth=2
	s_or_b32 exec_lo, exec_lo, s8
	v_add_nc_u32_e32 v46, 0x100, v46
	v_add_co_u32 v3, vcc_lo, 0x200, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v4, null, 0, v4, vcc_lo
	v_cmp_le_i32_e32 vcc_lo, s40, v46
	v_add_co_u32 v21, s8, 0x400, v21
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v22, null, 0, v22, s8
	s_or_b32 s11, vcc_lo, s11
	s_and_not1_b32 exec_lo, exec_lo, s11
	s_cbranch_execz .LBB3_39
.LBB3_18:                               ;   Parent Loop BB3_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v47, v7, v46
	s_mov_b32 s8, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s26, v47
	s_cbranch_execz .LBB3_17
; %bb.19:                               ;   in Loop: Header=BB3_18 Depth=2
	s_mov_b32 s44, -1
	s_mov_b32 s42, 0
	s_cmp_lt_i32 s41, 1
	s_mov_b32 s43, 0
                                        ; implicit-def: $vgpr47
	s_cbranch_scc0 .LBB3_28
; %bb.20:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_b32 vcc_lo, exec_lo, s44
	s_cbranch_vccnz .LBB3_31
.LBB3_21:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccz .LBB3_32
.LBB3_22:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB3_24
.LBB3_23:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v21
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v22, vcc_lo
	flat_load_b32 v47, v[47:48]
.LBB3_24:                               ;   in Loop: Header=BB3_18 Depth=2
	s_mov_b32 s44, -1
	s_mov_b32 s42, 0
	s_cmp_lt_i32 s41, 1
	s_mov_b32 s43, 0
                                        ; implicit-def: $vgpr48
	s_cbranch_scc0 .LBB3_33
; %bb.25:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_b32 vcc_lo, exec_lo, s44
	s_cbranch_vccnz .LBB3_36
.LBB3_26:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccz .LBB3_37
.LBB3_27:                               ;   in Loop: Header=BB3_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB3_16
	s_branch .LBB3_38
.LBB3_28:                               ;   in Loop: Header=BB3_18 Depth=2
	s_cmp_eq_u32 s41, 1
	s_mov_b32 s43, -1
                                        ; implicit-def: $vgpr47
	s_cbranch_scc0 .LBB3_30
; %bb.29:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v4, vcc_lo
	s_mov_b32 s43, 0
	flat_load_u16 v47, v[47:48]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v47, 16, v47
.LBB3_30:                               ;   in Loop: Header=BB3_18 Depth=2
	s_branch .LBB3_21
.LBB3_31:                               ;   in Loop: Header=BB3_18 Depth=2
	s_cmp_lg_u32 s41, 0
	s_mov_b32 s42, -1
	s_cselect_b32 s43, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB3_22
.LBB3_32:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v4, vcc_lo
	flat_load_u16 v47, v[47:48]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v47, v47
	s_cbranch_execz .LBB3_23
	s_branch .LBB3_24
.LBB3_33:                               ;   in Loop: Header=BB3_18 Depth=2
	s_cmp_eq_u32 s41, 1
	s_mov_b32 s43, -1
                                        ; implicit-def: $vgpr48
	s_cbranch_scc0 .LBB3_35
; %bb.34:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v4, vcc_lo
	s_mov_b32 s43, 0
	flat_load_u16 v48, v[48:49]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v48, 16, v48
.LBB3_35:                               ;   in Loop: Header=BB3_18 Depth=2
	s_branch .LBB3_26
.LBB3_36:                               ;   in Loop: Header=BB3_18 Depth=2
	s_cmp_lg_u32 s41, 0
	s_mov_b32 s42, -1
	s_cselect_b32 s43, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB3_27
.LBB3_37:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v4, vcc_lo
	flat_load_u16 v48, v[48:49]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v48, v48
	s_cbranch_execnz .LBB3_16
.LBB3_38:                               ;   in Loop: Header=BB3_18 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v21
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v22, vcc_lo
	flat_load_b32 v48, v[48:49]
	s_branch .LBB3_16
.LBB3_39:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB3_40:                               ;   in Loop: Header=BB3_4 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s9
	ds_store_b32 v29, v43
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB3_42
; %bb.41:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v29 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_42:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB3_44
; %bb.43:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v29 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_44:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB3_46
; %bb.45:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_46:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB3_48
; %bb.47:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_48:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB3_50
; %bb.49:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_50:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB3_52
; %bb.51:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_52:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB3_54
; %bb.53:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB3_54:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB3_56
; %bb.55:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_b32 v3, v33 offset:4100
	ds_load_b32 v4, v29
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v29, v3
.LBB3_56:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v17, v33 offset:4096
	ds_store_b32 v30, v42
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB3_58
; %bb.57:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v30 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_58:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB3_60
; %bb.59:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v30 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_60:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB3_62
; %bb.61:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_62:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB3_64
; %bb.63:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_64:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB3_66
; %bb.65:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_66:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB3_68
; %bb.67:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_68:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB3_70
; %bb.69:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB3_70:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB3_72
; %bb.71:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_b32 v3, v33 offset:2052
	ds_load_b32 v4, v30
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v30, v3
.LBB3_72:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v18, v33 offset:2048
	ds_store_b32 v28, v41
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB3_74
; %bb.73:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v28 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_74:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB3_76
; %bb.75:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v28 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_76:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB3_78
; %bb.77:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_78:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB3_80
; %bb.79:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_80:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB3_82
; %bb.81:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_82:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB3_84
; %bb.83:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_84:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB3_86
; %bb.85:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB3_86:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB3_88
; %bb.87:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_b32 v3, v33 offset:4
	ds_load_b32 v4, v28
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v28, v3
.LBB3_88:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v19, v33
	ds_store_b32 v31, v40
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB3_90
; %bb.89:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v31 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_90:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB3_92
; %bb.91:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v31 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_92:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB3_94
; %bb.93:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_94:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB3_96
; %bb.95:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_96:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB3_98
; %bb.97:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_98:                               ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB3_100
; %bb.99:                               ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_100:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB3_102
; %bb.101:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB3_102:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB3_104
; %bb.103:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_b32 v3, v33 offset:3076
	ds_load_b32 v4, v31
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v31, v3
.LBB3_104:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v20, v33 offset:3072
	ds_store_b32 v32, v26
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB3_106
; %bb.105:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v32 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_106:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB3_108
; %bb.107:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v32 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_108:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB3_110
; %bb.109:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_110:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB3_112
; %bb.111:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_112:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB3_114
; %bb.113:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_114:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB3_116
; %bb.115:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_116:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB3_118
; %bb.117:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB3_118:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB3_120
; %bb.119:                              ;   in Loop: Header=BB3_4 Depth=1
	ds_load_b32 v3, v33 offset:1028
	ds_load_b32 v4, v32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v32, v3
.LBB3_120:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s41, s2
	s_cbranch_execz .LBB3_3
; %bb.121:                              ;   in Loop: Header=BB3_4 Depth=1
	global_load_b64 v[3:4], v33, s[34:35] offset:40
	ds_load_b32 v26, v33 offset:1024
	s_ashr_i32 s11, s10, 31
	s_mov_b32 s34, -1
	s_lshl_b64 s[8:9], s[10:11], 2
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_f32_e32 vcc_lo, 0.5, v26
	v_cndmask_b32_e32 v23, v37, v23, vcc_lo
	v_add_co_u32 v21, vcc_lo, v24, s8
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v22, null, s9, v25, vcc_lo
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v26
	flat_store_b32 v[21:22], v23
	s_cbranch_vccz .LBB3_123
; %bb.122:                              ;   in Loop: Header=BB3_4 Depth=1
	s_lshl_b32 s34, s10, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s35, s34, 31
	s_lshl_b64 s[34:35], s[34:35], 2
	s_waitcnt vmcnt(0)
	v_add_co_u32 v21, vcc_lo, v3, s34
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v22, null, s35, v4, vcc_lo
	s_mov_b32 s34, 0
	flat_store_b32 v[21:22], v34
.LBB3_123:                              ;   in Loop: Header=BB3_4 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB3_3
; %bb.124:                              ;   in Loop: Header=BB3_4 Depth=1
	v_sub_nc_u32_e32 v7, s26, v7
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_min_i32_e32 v7, s40, v7
	v_cvt_f32_i32_e32 v7, v7
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v7, 1.0, v7
	v_div_scale_f32 v21, null, v7, v7, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v22, v21
	s_waitcnt_depctr 0xfff
	v_fma_f32 v23, -v21, v22, 1.0
	v_fmac_f32_e32 v22, v23, v22
	v_div_scale_f32 v24, vcc_lo, 1.0, v7, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v23, v24, v22
	v_fma_f32 v25, -v21, v23, v24
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v23, v25, v22
	v_fma_f32 v21, -v21, v23, v24
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v21, v21, v22, v23
	v_sub_f32_e32 v22, 1.0, v9
	v_add_co_u32 v13, vcc_lo, v13, s8
	v_add_co_ci_u32_e64 v14, null, s9, v14, vcc_lo
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v7, v21, v7, 1.0
	v_mul_f32_e32 v23, v7, v18
	v_dual_sub_f32 v18, 1.0, v10 :: v_dual_mul_f32 v21, v7, v17
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v17, v18, v23
	v_mul_f32_e32 v18, v22, v21
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_dual_fmac_f32 v17, v10, v38 :: v_dual_fmac_f32 v18, v9, v36
	v_readfirstlane_b32 s26, v23
	v_and_b32_e32 v10, 0x7f800000, v17
	flat_store_b32 v[13:14], v18
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v10
                                        ; implicit-def: $vgpr10
	s_and_saveexec_b32 s8, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_xor_b32 s8, exec_lo, s8
; %bb.125:                              ;   in Loop: Header=BB3_4 Depth=1
	v_bfe_u32 v10, v17, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v10, v17, v10, 0x7fff
; %bb.126:                              ;   in Loop: Header=BB3_4 Depth=1
	s_and_not1_saveexec_b32 s8, s8
; %bb.127:                              ;   in Loop: Header=BB3_4 Depth=1
	v_and_b32_e32 v10, 0xffff, v17
	v_or_b32_e32 v13, 0x10000, v17
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v10
	v_cndmask_b32_e32 v10, v13, v17, vcc_lo
; %bb.128:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_lshl_b64 s[8:9], s[10:11], 1
	v_fmac_f32_e32 v22, v9, v35
	v_add_co_u32 v13, vcc_lo, v15, s8
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v14, null, s9, v16, vcc_lo
	v_mul_f32_e32 v8, v8, v27
	flat_store_d16_hi_b16 v[13:14], v10
	global_load_b32 v10, v33, s[30:31] offset:72
	s_waitcnt vmcnt(0)
	v_fmac_f32_e32 v10, v7, v19
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v9, v39, v39 :: v_dual_max_f32 v10, 0, v10
	v_max_f32_e32 v9, v22, v9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v13, null, v9, v9, v18
	v_rcp_f32_e32 v14, v13
	s_waitcnt_depctr 0xfff
	v_fma_f32 v15, -v13, v14, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v14, v15, v14
	v_div_scale_f32 v16, vcc_lo, v18, v9, v18
	v_mul_f32_e32 v15, v16, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v22, -v13, v15, v16
	v_fmac_f32_e32 v15, v22, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v13, -v13, v15, v16
	v_div_fmas_f32 v13, v13, v14, v15
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v10
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v9, v13, v9, v18
	v_mul_f32_e32 v13, 0x4f800000, v10
	v_cndmask_b32_e32 v10, v10, v13, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_sqrt_f32_e32 v14, v10
	s_waitcnt_depctr 0xfff
	v_dual_add_f32 v9, v11, v9 :: v_dual_add_nc_u32 v22, 1, v14
	v_add_f32_e32 v13, v12, v9
	v_add_nc_u32_e32 v19, -1, v14
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fma_f32 v25, -v22, v14, v10
	v_div_scale_f32 v15, null, v13, v13, v21
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fma_f32 v23, -v19, v14, v10
	v_cmp_lt_f32_e64 s9, 0, v25
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_rcp_f32_e32 v16, v15
	v_cmp_ge_f32_e64 s8, 0, v23
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_4) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v14, v14, v19, s8
	v_div_scale_f32 v19, s8, v21, v13, v21
	s_waitcnt_depctr 0xfff
	v_fma_f32 v24, -v15, v16, 1.0
	v_cndmask_b32_e64 v14, v14, v22, s9
	v_fmac_f32_e32 v16, v24, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v22, v19, v16
	v_fma_f32 v24, -v15, v22, v19
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v23, 0x37800000, v14 :: v_dual_fmac_f32 v22, v24, v16
	v_cndmask_b32_e32 v14, v14, v23, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v10, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cndmask_b32_e32 v10, v14, v10, vcc_lo
	v_fma_f32 v14, -v15, v22, v19
	s_mov_b32 vcc_lo, s8
	s_mov_b32 s8, exec_lo
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v8, v10, v8
	v_div_fmas_f32 v10, v14, v16, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_mul_f32 v8, v5, v8 :: v_dual_mov_b32 v5, 1.0
	v_div_fixup_f32 v10, v10, v13, v21
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v13, v8, v8
	v_cmpx_nle_f32_e32 v10, v13
	s_cbranch_execz .LBB3_130
; %bb.129:                              ;   in Loop: Header=BB3_4 Depth=1
	v_add_f32_e32 v5, v12, v10
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v5, 0, v5
	v_mul_f32_e32 v10, 0x4b800000, v5
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v5
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v5, v5, v10, vcc_lo
	v_rsq_f32_e32 v5, v5
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v10, 0x45800000, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v5, v5, v10, vcc_lo
	v_mul_f32_e32 v5, v5, v8
.LBB3_130:                              ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	v_add_f32_e32 v8, v11, v18
	v_dual_max_f32 v10, v11, v11 :: v_dual_max_f32 v9, v9, v9
	v_add_f32_e32 v11, v11, v17
	v_mul_f32_e32 v7, v7, v20
	s_lshl_b32 s30, s10, 1
	s_delay_alu instid0(VALU_DEP_3)
	v_max_f32_e32 v8, v8, v10
	s_ashr_i32 s31, s30, 31
	v_max_f32_e32 v9, 0, v9
	v_cmp_gt_f32_e64 s8, v7, v1
	v_max_f32_e32 v1, v6, v6
	v_div_scale_f32 v10, null, v8, v8, v11
	v_div_scale_f32 v14, vcc_lo, v11, v8, v11
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v12, v10
	s_waitcnt_depctr 0xfff
	v_fma_f32 v13, -v10, v12, 1.0
	v_fmac_f32_e32 v12, v13, v12
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v13, v14, v12
	v_fma_f32 v15, -v10, v13, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v13, v15, v12
	v_fma_f32 v10, -v10, v13, v14
	v_mul_f32_e32 v14, 0x4b800000, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_4) | instid1(VALU_DEP_2)
	v_div_fmas_f32 v10, v10, v12, v13
	ds_load_b32 v12, v33 offset:5124
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v9
	v_div_fixup_f32 v8, v10, v8, v11
	v_cndmask_b32_e32 v9, v9, v14, vcc_lo
	v_cmp_gt_f32_e64 s9, v8, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_rsq_f32_e32 v7, v9
	s_and_b32 s8, s9, s8
	v_cndmask_b32_e64 v2, 1.0, 0.5, s8
	v_max_f32_e32 v5, v5, v5
	s_lshl_b64 s[8:9], s[30:31], 2
	s_waitcnt lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_3) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v8, v2, v12
	s_waitcnt_depctr 0xfff
	v_dual_mul_f32 v6, 0x45800000, v7 :: v_dual_min_f32 v5, v5, v1
	v_add_co_u32 v1, s8, v3, s8
	v_add_co_ci_u32_e64 v2, null, s9, v4, s8
	s_delay_alu instid0(VALU_DEP_3)
	v_dual_cndmask_b32 v4, v7, v6 :: v_dual_mul_f32 v3, v5, v8
	s_and_not1_b32 vcc_lo, exec_lo, s24
	flat_store_b64 v[1:2], v[3:4]
	s_cbranch_vccnz .LBB3_3
; %bb.131:                              ;   in Loop: Header=BB3_4 Depth=1
	s_and_b32 s8, s26, 0x7f800000
	s_mov_b32 s9, -1
	s_cmp_eq_u32 s8, 0x7f800000
                                        ; implicit-def: $sgpr8
	s_cbranch_scc1 .LBB3_133
; %bb.132:                              ;   in Loop: Header=BB3_4 Depth=1
	s_bfe_u32 s8, s26, 0x10010
	s_mov_b32 s9, 0
	s_add_i32 s8, s26, s8
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s8, 0x7fff
.LBB3_133:                              ;   in Loop: Header=BB3_4 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s9
	s_cbranch_vccnz .LBB3_2
; %bb.134:                              ;   in Loop: Header=BB3_4 Depth=1
	s_and_b32 s8, s26, 0xffff
	s_or_b32 s9, s26, 0x10000
	s_cmp_eq_u32 s8, 0
	s_cselect_b32 s8, s26, s9
	s_branch .LBB3_2
.LBB3_135:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
		.amdhsa_group_segment_fixed_size 5128
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 328
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 52
		.amdhsa_next_free_sgpr 48
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 45
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end3:
	.size	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii, .Lfunc_end3-_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
                                        ; -- End function
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.num_vgpr, 52
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.num_agpr, 0
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.numbered_sgpr, 48
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.private_seg_size, 0
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.uses_vcc, 1
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.uses_flat_scratch, 0
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.has_dyn_sized_stack, 0
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.has_recursion, 0
	.set _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 5728
; TotalNumSgprs: 50
; NumVgprs: 52
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 5128 bytes/workgroup (compile time only)
; SGPRBlocks: 6
; VGPRBlocks: 6
; NumSGPRsForWavesPerEU: 50
; NumVGPRsForWavesPerEU: 52
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z13blapo_group_dPKfPfS1_i ; -- Begin function _Z13blapo_group_dPKfPfS1_i
	.globl	_Z13blapo_group_dPKfPfS1_i
	.p2align	8
	.type	_Z13blapo_group_dPKfPfS1_i,@function
_Z13blapo_group_dPKfPfS1_i:             ; @_Z13blapo_group_dPKfPfS1_i
; %bb.0:
	s_load_b32 s2, s[0:1], 0x18
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e32 vcc_lo, s2, v0
	s_and_saveexec_b32 s2, vcc_lo
	s_cbranch_execz .LBB4_2
; %bb.1:
	s_load_b128 s[4:7], s[0:1], 0x0
	v_mul_u32_u24_e32 v1, 24, v0
	s_load_b64 s[0:1], s[0:1], 0x10
	s_delay_alu instid0(VALU_DEP_1)
	v_lshlrev_b32_e32 v1, 2, v1
	s_waitcnt lgkmcnt(0)
	global_load_b64 v[1:2], v1, s[4:5] offset:4
	v_lshlrev_b32_e32 v0, 2, v0
	global_load_b32 v3, v0, s[6:7]
	s_waitcnt vmcnt(1)
	v_sub_f32_e32 v4, 1.0, v1
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_dual_fmac_f32 v4, v1, v3 :: v_dual_sub_f32 v3, 1.0, v2
	global_store_b32 v0, v4, s[6:7]
	global_load_b32 v1, v0, s[0:1]
	s_waitcnt vmcnt(0)
	v_fmac_f32_e32 v3, v2, v1
	global_store_b32 v0, v3, s[0:1]
.LBB4_2:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z13blapo_group_dPKfPfS1_i
		.amdhsa_group_segment_fixed_size 0
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 28
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 5
		.amdhsa_next_free_sgpr 8
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 2
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end4:
	.size	_Z13blapo_group_dPKfPfS1_i, .Lfunc_end4-_Z13blapo_group_dPKfPfS1_i
                                        ; -- End function
	.set _Z13blapo_group_dPKfPfS1_i.num_vgpr, 5
	.set _Z13blapo_group_dPKfPfS1_i.num_agpr, 0
	.set _Z13blapo_group_dPKfPfS1_i.numbered_sgpr, 8
	.set _Z13blapo_group_dPKfPfS1_i.private_seg_size, 0
	.set _Z13blapo_group_dPKfPfS1_i.uses_vcc, 1
	.set _Z13blapo_group_dPKfPfS1_i.uses_flat_scratch, 0
	.set _Z13blapo_group_dPKfPfS1_i.has_dyn_sized_stack, 0
	.set _Z13blapo_group_dPKfPfS1_i.has_recursion, 0
	.set _Z13blapo_group_dPKfPfS1_i.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 136
; TotalNumSgprs: 10
; NumVgprs: 5
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 0 bytes/workgroup (compile time only)
; SGPRBlocks: 1
; VGPRBlocks: 0
; NumSGPRsForWavesPerEU: 10
; NumVGPRsForWavesPerEU: 5
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z12blapo_updatePKxPKiiPKfPvii ; -- Begin function _Z12blapo_updatePKxPKiiPKfPvii
	.globl	_Z12blapo_updatePKxPKiiPKfPvii
	.p2align	8
	.type	_Z12blapo_updatePKxPKiiPKfPvii,@function
_Z12blapo_updatePKxPKiiPKfPvii:         ; @_Z12blapo_updatePKxPKiiPKfPvii
; %bb.0:
	s_load_b64 s[20:21], s[0:1], 0x28
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s21
	s_cbranch_scc1 .LBB5_90
; %bb.1:
	s_mov_b32 s10, s15
	s_clause 0x3
	s_load_b32 s28, s[0:1], 0x10
	s_load_b128 s[12:15], s[0:1], 0x0
	s_load_b128 s[16:19], s[0:1], 0x18
	s_load_b32 s26, s[0:1], 0x30
	v_dual_mov_b32 v12, 0 :: v_dual_lshlrev_b32 v11, 2, v0
	v_cmp_eq_u32_e64 s2, 0, v0
	v_cmp_gt_u32_e64 s0, 0x80, v0
	v_cmp_gt_u32_e64 s1, 64, v0
	v_cmp_gt_u32_e64 s3, 32, v0
	v_cmp_gt_u32_e64 s4, 16, v0
	v_cmp_gt_u32_e64 s5, 8, v0
	v_cmp_gt_u32_e64 s6, 4, v0
	v_cmp_gt_u32_e64 s7, 2, v0
	v_add_nc_u32_e32 v13, 0x400, v11
	s_mov_b32 s23, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s28, 1
	s_cselect_b32 s27, -1, 0
	s_add_i32 s28, s28, -1
	s_cmp_lg_u32 s20, 0
	s_cselect_b32 s20, -1, 0
	s_add_u32 s29, s14, 16
	s_addc_u32 s30, s15, 0
	s_branch .LBB5_5
.LBB5_2:                                ;   in Loop: Header=BB5_5 Depth=1
	s_ashr_i32 s11, s10, 31
	v_mov_b32_e32 v1, s8
	s_lshl_b64 s[24:25], s[10:11], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s24, s18, s24
	s_addc_u32 s25, s19, s25
	global_store_d16_hi_b16 v12, v1, s[24:25]
.LBB5_3:                                ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
.LBB5_4:                                ;   in Loop: Header=BB5_5 Depth=1
	s_add_i32 s10, s10, s26
	s_waitcnt_vscnt null, 0x0
	s_cmp_ge_i32 s10, s21
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB5_90
.LBB5_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_7 Depth 2
                                        ;     Child Loop BB5_15 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s27
	s_mov_b32 s22, s23
	s_cbranch_vccnz .LBB5_9
; %bb.6:                                ;   in Loop: Header=BB5_5 Depth=1
	s_mov_b32 s8, 0
	s_mov_b32 s9, s28
.LBB5_7:                                ;   Parent Loop BB5_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s11, s8, s9
	s_add_i32 s11, s11, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s11, s11, 1
	s_mul_i32 s22, s11, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[24:25], s[22:23], 2
	s_add_u32 s24, s29, s24
	s_addc_u32 s25, s30, s25
	global_load_b32 v1, v12, s[24:25]
	s_add_i32 s24, s11, -1
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s22, v1
	s_cmp_gt_i32 s22, s10
	s_cselect_b32 s9, s24, s9
	s_cselect_b32 s8, s8, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s8, s9
	s_cbranch_scc1 .LBB5_7
; %bb.8:                                ;   in Loop: Header=BB5_5 Depth=1
	s_mul_i32 s22, s8, 6
.LBB5_9:                                ;   in Loop: Header=BB5_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[8:9], s[22:23], 2
	s_add_u32 s8, s14, s8
	s_addc_u32 s9, s15, s9
	s_clause 0x1
	global_load_b64 v[9:10], v12, s[8:9] offset:16
	global_load_b96 v[5:7], v12, s[8:9]
	s_lshl_b64 s[8:9], s[22:23], 3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s24, s12, s8
	s_addc_u32 s25, s13, s9
	s_waitcnt vmcnt(1)
	v_readfirstlane_b32 s11, v10
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s22, v5
	v_readfirstlane_b32 s33, v6
	v_readfirstlane_b32 s31, v7
	s_mul_i32 s8, s11, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s9, s8, 31
	s_lshl_b64 s[8:9], s[8:9], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s8, s16, s8
	s_addc_u32 s9, s17, s9
	s_clause 0x2
	global_load_b128 v[1:4], v12, s[24:25]
	global_load_b32 v10, v12, s[8:9]
	global_load_b32 v14, v12, s[8:9] offset:72
	s_and_saveexec_b32 s34, s2
	s_cbranch_execz .LBB5_11
; %bb.10:                               ;   in Loop: Header=BB5_5 Depth=1
	s_clause 0x1
	global_load_b128 v[5:8], v12, s[24:25] offset:32
	global_load_b32 v15, v12, s[8:9] offset:24
	s_lshl_b32 s24, s10, 1
	s_ashr_i32 s11, s10, 31
	s_ashr_i32 s25, s24, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	s_lshl_b64 s[8:9], s[24:25], 2
	s_waitcnt vmcnt(1)
	v_add_co_u32 v7, vcc_lo, v7, s8
	v_add_co_ci_u32_e64 v8, null, s9, v8, vcc_lo
	s_lshl_b64 s[8:9], s[10:11], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	v_add_co_u32 v5, vcc_lo, v5, s8
	flat_load_b32 v16, v[7:8]
	v_add_co_ci_u32_e64 v6, null, s9, v6, vcc_lo
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v12, v16 offset:2052
	flat_load_b32 v7, v[7:8] offset:4
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v12, v7 offset:2060
	flat_load_b32 v5, v[5:6]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v12, v5 offset:2048
	ds_store_b32 v12, v15 offset:2056
.LBB5_11:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s34
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b128 v[5:8], v12 offset:2048
	v_sub_nc_u32_e32 v9, s10, v9
	v_dual_mov_b32 v17, 0 :: v_dual_mov_b32 v16, 0
	s_mov_b32 s11, exec_lo
	s_delay_alu instid0(VALU_DEP_2)
	v_mul_lo_u32 v15, s31, v9
	s_waitcnt lgkmcnt(0)
	v_cmp_le_f32_e64 s8, 0, v6
	v_cmpx_gt_i32_e64 s31, v0
	s_cbranch_execz .LBB5_52
; %bb.12:                               ;   in Loop: Header=BB5_5 Depth=1
	v_dual_max_f32 v20, v5, v5 :: v_dual_add_nc_u32 v9, v0, v15
	v_mul_f32_e64 v18, v6, -v10
	v_max_f32_e64 v19, -v5, -v5
	v_dual_mov_b32 v17, 0 :: v_dual_mov_b32 v16, 0
	s_delay_alu instid0(VALU_DEP_4) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_ashrrev_i32_e32 v10, 31, v9
	v_mov_b32_e32 v21, v0
	s_mov_b32 s24, 0
	v_lshlrev_b64 v[5:6], 1, v[9:10]
	v_lshlrev_b64 v[9:10], 2, v[9:10]
	s_branch .LBB5_15
.LBB5_13:                               ;   in Loop: Header=BB5_15 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_sub_f32_e32 v23, v24, v22
	v_dual_fmac_f32 v16, v22, v22 :: v_dual_fmac_f32 v17, v23, v23
.LBB5_14:                               ;   in Loop: Header=BB5_15 Depth=2
	s_or_b32 exec_lo, exec_lo, s9
	v_add_nc_u32_e32 v21, 0x100, v21
	v_add_co_u32 v5, vcc_lo, 0x200, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v6, null, 0, v6, vcc_lo
	v_cmp_le_i32_e32 vcc_lo, s31, v21
	v_add_co_u32 v9, s9, 0x400, v9
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v10, null, 0, v10, s9
	s_or_b32 s24, vcc_lo, s24
	s_and_not1_b32 exec_lo, exec_lo, s24
	s_cbranch_execz .LBB5_51
.LBB5_15:                               ;   Parent Loop BB5_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v22, v15, v21
	s_mov_b32 s9, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s22, v22
	s_cbranch_execz .LBB5_14
; %bb.16:                               ;   in Loop: Header=BB5_15 Depth=2
	s_mov_b32 s35, -1
	s_mov_b32 s25, 0
	s_cmp_lt_i32 s33, 1
	s_mov_b32 s34, 0
                                        ; implicit-def: $vgpr23
	s_cbranch_scc0 .LBB5_26
; %bb.17:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB5_29
.LBB5_18:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB5_30
.LBB5_19:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccnz .LBB5_21
.LBB5_20:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v10, vcc_lo
	flat_load_b32 v23, v[22:23]
.LBB5_21:                               ;   in Loop: Header=BB5_15 Depth=2
	s_mov_b32 s35, -1
	s_mov_b32 s25, 0
	s_cmp_lt_i32 s33, 1
	s_mov_b32 s34, 0
                                        ; implicit-def: $vgpr22
	s_cbranch_scc0 .LBB5_31
; %bb.22:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB5_34
.LBB5_23:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB5_35
.LBB5_24:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccz .LBB5_36
.LBB5_25:                               ;   in Loop: Header=BB5_15 Depth=2
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v24, v22
	s_and_not1_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccnz .LBB5_13
	s_branch .LBB5_37
.LBB5_26:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
                                        ; implicit-def: $vgpr23
	s_cbranch_scc0 .LBB5_28
; %bb.27:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_load_u16 v22, v[22:23]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v23, 16, v22
.LBB5_28:                               ;   in Loop: Header=BB5_15 Depth=2
	s_branch .LBB5_18
.LBB5_29:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB5_19
.LBB5_30:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v6, vcc_lo
	flat_load_u16 v22, v[22:23]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v23, v22
	s_cbranch_execz .LBB5_20
	s_branch .LBB5_21
.LBB5_31:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
                                        ; implicit-def: $vgpr22
	s_cbranch_scc0 .LBB5_33
; %bb.32:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_load_u16 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v22, 16, v22
.LBB5_33:                               ;   in Loop: Header=BB5_15 Depth=2
	s_branch .LBB5_23
.LBB5_34:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB5_24
.LBB5_35:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v6, vcc_lo
	flat_load_u16 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v22, v22
	s_cbranch_execnz .LBB5_25
.LBB5_36:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v10, vcc_lo
	flat_load_b32 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v24, v22
	s_and_not1_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccnz .LBB5_13
.LBB5_37:                               ;   in Loop: Header=BB5_15 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_max_f32_e32 v23, v23, v23
	s_mov_b32 s35, -1
	s_mov_b32 s25, 0
	s_cmp_lt_i32 s33, 1
	s_mov_b32 s34, 0
	v_maxmin_f32 v23, v23, v19, v20
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v24, v7, v22 :: v_dual_mul_f32 v23, v8, v23
	v_fmac_f32_e32 v24, v18, v23
	s_cbranch_scc0 .LBB5_41
; %bb.38:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB5_48
.LBB5_39:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB5_49
.LBB5_40:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccnz .LBB5_13
	s_branch .LBB5_50
.LBB5_41:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
	s_cbranch_scc0 .LBB5_47
; %bb.42:                               ;   in Loop: Header=BB5_15 Depth=2
	v_and_b32_e32 v23, 0x7f800000, v24
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v23
                                        ; implicit-def: $vgpr23
	s_and_saveexec_b32 s34, vcc_lo
	s_xor_b32 s34, exec_lo, s34
; %bb.43:                               ;   in Loop: Header=BB5_15 Depth=2
	v_bfe_u32 v23, v24, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v23, v24, v23, 0x7fff
; %bb.44:                               ;   in Loop: Header=BB5_15 Depth=2
	s_and_not1_saveexec_b32 s34, s34
; %bb.45:                               ;   in Loop: Header=BB5_15 Depth=2
	v_and_b32_e32 v23, 0xffff, v24
	v_or_b32_e32 v25, 0x10000, v24
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v23
	v_cndmask_b32_e32 v23, v25, v24, vcc_lo
; %bb.46:                               ;   in Loop: Header=BB5_15 Depth=2
	s_or_b32 exec_lo, exec_lo, s34
	v_add_co_u32 v25, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, v2, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_store_d16_hi_b16 v[25:26], v23
.LBB5_47:                               ;   in Loop: Header=BB5_15 Depth=2
	s_branch .LBB5_39
.LBB5_48:                               ;   in Loop: Header=BB5_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB5_40
.LBB5_49:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v25, vcc_lo, v1, v5
	v_cvt_f16_f32_e32 v23, v24
	v_add_co_ci_u32_e64 v26, null, v2, v6, vcc_lo
	flat_store_b16 v[25:26], v23
	s_cbranch_execnz .LBB5_13
.LBB5_50:                               ;   in Loop: Header=BB5_15 Depth=2
	v_add_co_u32 v25, vcc_lo, v1, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, v2, v10, vcc_lo
	flat_store_b32 v[25:26], v24
	s_branch .LBB5_13
.LBB5_51:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s24
.LBB5_52:                               ;   in Loop: Header=BB5_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s11
	s_and_b32 s8, s20, s8
	s_and_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccz .LBB5_4
; %bb.53:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_store_b32 v11, v17
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB5_55
; %bb.54:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v11 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_55:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB5_57
; %bb.56:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v11 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_57:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB5_59
; %bb.58:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_59:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB5_61
; %bb.60:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_61:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB5_63
; %bb.62:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_63:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB5_65
; %bb.64:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_65:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB5_67
; %bb.66:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB5_67:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB5_69
; %bb.68:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_b32 v1, v12 offset:4
	ds_load_b32 v2, v11
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v11, v1
.LBB5_69:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v1, v12
	ds_store_b32 v13, v16
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB5_71
; %bb.70:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_stride64_b32 v[2:3], v13 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_71:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB5_73
; %bb.72:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_stride64_b32 v[2:3], v13 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_73:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB5_75
; %bb.74:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_75:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB5_77
; %bb.76:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_77:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB5_79
; %bb.78:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_79:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB5_81
; %bb.80:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_81:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB5_83
; %bb.82:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB5_83:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB5_85
; %bb.84:                               ;   in Loop: Header=BB5_5 Depth=1
	ds_load_b32 v2, v12 offset:1028
	ds_load_b32 v3, v13
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v2, v3
	ds_store_b32 v13, v2
.LBB5_85:                               ;   in Loop: Header=BB5_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB5_3
; %bb.86:                               ;   in Loop: Header=BB5_5 Depth=1
	v_sub_nc_u32_e32 v2, s22, v15
	s_mov_b32 s22, -1
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_min_i32_e32 v2, s31, v2
	v_cvt_f32_i32_e32 v2, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v2, 1.0, v2
	v_div_scale_f32 v3, null, v2, v2, 1.0
	v_div_scale_f32 v6, vcc_lo, 1.0, v2, 1.0
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v4, v3
	s_waitcnt_depctr 0xfff
	v_fma_f32 v5, -v3, v4, 1.0
	v_fmac_f32_e32 v4, v5, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v5, v6, v4
	v_fma_f32 v7, -v3, v5, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v5, v7, v4
	ds_load_b32 v7, v12 offset:1024
	v_fma_f32 v3, -v3, v5, v6
	v_div_fmas_f32 v3, v3, v4, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_fixup_f32 v2, v3, v2, 1.0
	v_max_f32_e32 v3, v14, v14
	v_mul_f32_e32 v1, v2, v1
	s_waitcnt lgkmcnt(0)
	v_fma_f32 v2, v2, v7, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v1, 0, v1 :: v_dual_max_f32 v2, v2, v3
	v_div_scale_f32 v3, null, v2, v2, v1
	v_div_scale_f32 v6, vcc_lo, v1, v2, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v4, v3
	s_waitcnt_depctr 0xfff
	v_fma_f32 v5, -v3, v4, 1.0
	v_fmac_f32_e32 v4, v5, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v5, v6, v4
	v_fma_f32 v7, -v3, v5, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v5, v7, v4
	v_fma_f32 v3, -v3, v5, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v3, v3, v4, v5
	v_div_fixup_f32 v1, v3, v2, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v2, 0x4f800000, v1
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v1
	v_cndmask_b32_e32 v1, v1, v2, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_3) | instid1(VALU_DEP_2)
	v_sqrt_f32_e32 v2, v1
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v3, -1, v2
	v_add_nc_u32_e32 v4, 1, v2
	v_fma_f32 v5, -v3, v2, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v6, -v4, v2, v1
	v_cmp_ge_f32_e64 s8, 0, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cndmask_b32_e64 v2, v2, v3, s8
	v_cmp_lt_f32_e64 s8, 0, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v2, v2, v4, s8
                                        ; implicit-def: $sgpr8
	v_mul_f32_e32 v3, 0x37800000, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v1, 0x260
	v_cndmask_b32_e32 v1, v2, v1, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_and_b32_e32 v2, 0x7f800000, v1
	v_readfirstlane_b32 s11, v1
	v_cmp_eq_u32_e32 vcc_lo, 0x7f800000, v2
	s_cbranch_vccnz .LBB5_88
; %bb.87:                               ;   in Loop: Header=BB5_5 Depth=1
	s_bfe_u32 s8, s11, 0x10010
	s_mov_b32 s22, 0
	s_add_i32 s8, s11, s8
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s8, 0x7fff
.LBB5_88:                               ;   in Loop: Header=BB5_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s22
	s_cbranch_vccnz .LBB5_2
; %bb.89:                               ;   in Loop: Header=BB5_5 Depth=1
	s_and_b32 s8, s11, 0xffff
	s_or_b32 s22, s11, 0x10000
	s_cmp_eq_u32 s8, 0
	s_cselect_b32 s8, s11, s22
	s_branch .LBB5_2
.LBB5_90:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z12blapo_updatePKxPKiiPKfPvii
		.amdhsa_group_segment_fixed_size 2064
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 304
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 27
		.amdhsa_next_free_sgpr 36
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 24
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end5:
	.size	_Z12blapo_updatePKxPKiiPKfPvii, .Lfunc_end5-_Z12blapo_updatePKxPKiiPKfPvii
                                        ; -- End function
	.set _Z12blapo_updatePKxPKiiPKfPvii.num_vgpr, 27
	.set _Z12blapo_updatePKxPKiiPKfPvii.num_agpr, 0
	.set _Z12blapo_updatePKxPKiiPKfPvii.numbered_sgpr, 36
	.set _Z12blapo_updatePKxPKiiPKfPvii.private_seg_size, 0
	.set _Z12blapo_updatePKxPKiiPKfPvii.uses_vcc, 1
	.set _Z12blapo_updatePKxPKiiPKfPvii.uses_flat_scratch, 0
	.set _Z12blapo_updatePKxPKiiPKfPvii.has_dyn_sized_stack, 0
	.set _Z12blapo_updatePKxPKiiPKfPvii.has_recursion, 0
	.set _Z12blapo_updatePKxPKiiPKfPvii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 3064
; TotalNumSgprs: 38
; NumVgprs: 27
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 2064 bytes/workgroup (compile time only)
; SGPRBlocks: 4
; VGPRBlocks: 3
; NumSGPRsForWavesPerEU: 38
; NumVGPRsForWavesPerEU: 27
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi ; -- Begin function _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
	.globl	_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
	.p2align	8
	.type	_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi,@function
_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi: ; @_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
; %bb.0:
	s_load_b64 s[10:11], s[0:1], 0x10
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s10
	s_cbranch_scc1 .LBB6_19
; %bb.1:
	s_clause 0x1
	s_load_b128 s[4:7], s[0:1], 0x0
	s_load_b32 s12, s[0:1], 0x48
	v_dual_mov_b32 v1, 0 :: v_dual_lshlrev_b32 v14, 2, v0
	v_lshlrev_b32_e32 v13, 1, v0
	s_mov_b32 s20, 0
	s_delay_alu instid0(VALU_DEP_2)
	v_mov_b32_e32 v2, v1
	v_mov_b32_e32 v3, v1
	v_mov_b32_e32 v4, v1
	v_mov_b32_e32 v5, v1
	v_mov_b32_e32 v6, v1
	v_mov_b32_e32 v7, v1
	v_mov_b32_e32 v8, v1
	s_mov_b32 s21, s20
	s_branch .LBB6_5
.LBB6_2:                                ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s3
.LBB6_3:                                ;   in Loop: Header=BB6_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s14
	s_lshl_b32 s2, s13, 3
	s_mov_b32 m0, s13
	s_lshl_b64 s[2:3], 0xff, s2
	v_movrels_b32_e32 v9, v1
	s_and_b32 s9, s3, 0x1010101
	s_and_b32 s8, s2, 0x1010101
	s_and_not1_b64 s[2:3], s[20:21], s[2:3]
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b64 s[2:3], s[8:9], s[2:3]
	v_add_f32_e32 v9, v9, v15
	s_lshr_b32 s8, s3, 16
	s_bfe_u32 s9, s3, 0x80010
	s_and_b32 s8, s8, 0xff00
	s_pack_lh_b32_b16 s13, 0, s2
	s_or_b32 s8, s9, s8
	s_and_b32 s2, s2, 0xffff
	s_lshl_b32 s8, s8, 16
	s_and_b32 s3, s3, 0xffff
	s_or_b32 s20, s2, s13
	s_or_b32 s21, s3, s8
	v_movreld_b32_e32 v1, v9
.LBB6_4:                                ;   in Loop: Header=BB6_5 Depth=1
	s_add_i32 s15, s12, s15
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s15, s10
	s_cbranch_scc1 .LBB6_20
.LBB6_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_9 Depth 2
	s_mul_i32 s2, s15, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s3, s2, 31
	s_lshl_b64 s[8:9], s[2:3], 2
	s_waitcnt lgkmcnt(0)
	s_add_u32 s8, s6, s8
	s_addc_u32 s9, s7, s9
	s_load_b32 s13, s[8:9], 0x14
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_u32 s13, 7
	s_cselect_b32 s14, -1, 0
	s_cmp_ge_i32 s13, s11
	s_cselect_b32 s16, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_or_b32 s14, s14, s16
	s_and_b32 vcc_lo, exec_lo, s14
	s_cbranch_vccnz .LBB6_4
; %bb.6:                                ;   in Loop: Header=BB6_5 Depth=1
	s_load_b64 s[8:9], s[8:9], 0x0
	v_mov_b32_e32 v15, 0
	s_mov_b32 s14, exec_lo
	s_waitcnt lgkmcnt(0)
	v_cmpx_gt_i32_e64 s8, v0
	s_cbranch_execz .LBB6_3
; %bb.7:                                ;   in Loop: Header=BB6_5 Depth=1
	s_lshl_b64 s[2:3], s[2:3], 3
	v_dual_mov_b32 v15, 0 :: v_dual_mov_b32 v16, v0
	s_add_u32 s2, s4, s2
	s_addc_u32 s3, s5, s3
	s_load_b64 s[2:3], s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v9, s16, s2, v13
	v_add_co_u32 v11, s2, s2, v14
	v_add_co_ci_u32_e64 v10, null, s3, 0, s16
	v_add_co_ci_u32_e64 v12, null, s3, 0, s2
	s_mov_b32 s3, 0
	s_branch .LBB6_9
.LBB6_8:                                ;   in Loop: Header=BB6_9 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_dual_fmac_f32 v15, v17, v17 :: v_dual_add_nc_u32 v16, 0x100, v16
	v_add_co_u32 v9, vcc_lo, 0x200, v9
	v_add_co_ci_u32_e64 v10, null, 0, v10, vcc_lo
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_cmp_le_i32_e32 vcc_lo, s8, v16
	v_add_co_u32 v11, s2, 0x400, v11
	v_add_co_ci_u32_e64 v12, null, 0, v12, s2
	s_or_b32 s3, vcc_lo, s3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s3
	s_cbranch_execz .LBB6_2
.LBB6_9:                                ;   Parent Loop BB6_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_mov_b32 s17, -1
	s_mov_b32 s2, 0
	s_cmp_lt_i32 s9, 1
	s_mov_b32 s16, 0
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB6_13
; %bb.10:                               ;   in Loop: Header=BB6_9 Depth=2
	s_and_b32 vcc_lo, exec_lo, s17
	s_cbranch_vccnz .LBB6_16
.LBB6_11:                               ;   in Loop: Header=BB6_9 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccz .LBB6_17
.LBB6_12:                               ;   in Loop: Header=BB6_9 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s2
	s_cbranch_vccnz .LBB6_8
	s_branch .LBB6_18
.LBB6_13:                               ;   in Loop: Header=BB6_9 Depth=2
	s_cmp_eq_u32 s9, 1
	s_mov_b32 s16, -1
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB6_15
; %bb.14:                               ;   in Loop: Header=BB6_9 Depth=2
	flat_load_u16 v17, v[9:10]
	s_mov_b32 s16, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v17, 16, v17
.LBB6_15:                               ;   in Loop: Header=BB6_9 Depth=2
	s_branch .LBB6_11
.LBB6_16:                               ;   in Loop: Header=BB6_9 Depth=2
	s_cmp_lg_u32 s9, 0
	s_mov_b32 s2, -1
	s_cselect_b32 s16, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB6_12
.LBB6_17:                               ;   in Loop: Header=BB6_9 Depth=2
	flat_load_u16 v17, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v17, v17
	s_cbranch_execnz .LBB6_8
.LBB6_18:                               ;   in Loop: Header=BB6_9 Depth=2
	flat_load_b32 v17, v[11:12]
	s_branch .LBB6_8
.LBB6_19:
	v_mov_b32_e32 v8, 0
	s_mov_b32 s21, 0
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	s_mov_b32 s20, s21
	v_mov_b32_e32 v7, v8
	v_mov_b32_e32 v6, v8
	v_mov_b32_e32 v5, v8
	v_mov_b32_e32 v4, v8
	v_mov_b32_e32 v3, v8
	v_mov_b32_e32 v2, v8
	v_mov_b32_e32 v1, v8
.LBB6_20:
	s_load_b256 s[12:19], s[0:1], 0x18
	s_lshr_b32 s30, s21, 8
	s_lshr_b32 s10, s21, 16
	s_lshr_b32 s31, s21, 24
	s_lshr_b32 s33, s20, 16
	s_lshr_b32 s34, s20, 8
	s_lshr_b64 s[22:23], s[20:21], 24
	s_cmp_gt_i32 s11, 0
	s_mov_b32 s25, 0
	s_cselect_b32 s23, -1, 0
	s_cmp_lt_i32 s11, 1
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_cbranch_scc1 .LBB6_45
; %bb.21:
	s_and_b32 s9, s20, 0xff
	s_lshl_b32 s24, s34, 8
	s_and_b32 s26, s33, 0xff
	s_lshl_b32 s27, s22, 8
	s_or_b32 s9, s9, s24
	s_or_b32 s24, s26, s27
	s_and_b32 s26, s21, 0xff
	s_lshl_b32 s27, s30, 8
	s_and_b32 s28, s10, 0xff
	s_lshl_b32 s29, s31, 8
	s_or_b32 s26, s26, s27
	s_or_b32 s27, s28, s29
	v_cmp_gt_u32_e64 s2, 0x80, v0
	v_cmp_gt_u32_e64 s3, 64, v0
	v_cmp_gt_u32_e64 s4, 32, v0
	v_cmp_gt_u32_e64 s5, 16, v0
	v_cmp_gt_u32_e64 s6, 8, v0
	v_cmp_gt_u32_e64 s7, 4, v0
	v_cmp_gt_u32_e64 s8, 2, v0
	v_mov_b32_e32 v11, 0
	s_and_b32 s9, s9, 0xffff
	s_lshl_b32 s24, s24, 16
	s_and_b32 s28, s26, 0xffff
	s_lshl_b32 s27, s27, 16
	s_or_b32 s26, s9, s24
	s_or_b32 s27, s28, s27
	s_mov_b32 s24, s25
	s_branch .LBB6_24
.LBB6_22:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s36
.LBB6_23:                               ;   in Loop: Header=BB6_24 Depth=1
	s_add_i32 s24, s24, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s24, s11
	s_cbranch_scc1 .LBB6_45
.LBB6_24:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_44 Depth 2
	s_lshl_b32 s9, s24, 3
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b64 s[28:29], s[26:27], s9
	s_bitcmp0_b32 s28, 0
	s_cbranch_scc1 .LBB6_23
; %bb.25:                               ;   in Loop: Header=BB6_24 Depth=1
	s_mov_b32 m0, s24
	s_lshl_b32 s35, s24, 10
	v_movrels_b32_e32 v10, v1
	v_lshl_add_u32 v9, v0, 2, s35
	ds_store_b32 v9, v10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB6_27
; %bb.26:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_27:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s3
	s_cbranch_execz .LBB6_29
; %bb.28:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_29:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s4
	s_cbranch_execz .LBB6_31
; %bb.30:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_31:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s5
	s_cbranch_execz .LBB6_33
; %bb.32:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_33:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s6
	s_cbranch_execz .LBB6_35
; %bb.34:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_35:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s7
	s_cbranch_execz .LBB6_37
; %bb.36:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_37:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s8
	s_cbranch_execz .LBB6_39
; %bb.38:                               ;   in Loop: Header=BB6_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB6_39:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, vcc_lo
	s_cbranch_execz .LBB6_41
; %bb.40:                               ;   in Loop: Header=BB6_24 Depth=1
	v_mov_b32_e32 v10, s35
	ds_load_b32 v10, v10 offset:4
	ds_load_b32 v12, v9
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v12
	ds_store_b32 v9, v10
.LBB6_41:                               ;   in Loop: Header=BB6_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s36, vcc_lo
	s_cbranch_execz .LBB6_22
; %bb.42:                               ;   in Loop: Header=BB6_24 Depth=1
	s_mov_b32 s37, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v9, s37, 0
	v_cmp_eq_u32_e64 s9, 0, v9
	s_and_b32 s9, exec_lo, s9
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s9
	s_cbranch_execz .LBB6_22
; %bb.43:                               ;   in Loop: Header=BB6_24 Depth=1
	s_lshl_b64 s[28:29], s[24:25], 2
	v_mov_b32_e32 v9, s35
	s_add_u32 s28, s14, s28
	s_addc_u32 s29, s15, s29
	s_bcnt1_i32_b32 s9, s37
	global_load_b32 v10, v11, s[28:29]
	ds_load_b32 v9, v9
	v_cvt_f32_ubyte0_e32 v12, s9
	s_mov_b32 s35, 0
	s_waitcnt lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v12, v9, v12
.LBB6_44:                               ;   Parent Loop BB6_24 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v9, v10, v12
	global_atomic_cmpswap_b32 v9, v11, v[9:10], s[28:29] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s9, v9, v10
	v_mov_b32_e32 v10, v9
	s_or_b32 s35, s9, s35
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s35
	s_cbranch_execnz .LBB6_44
	s_branch .LBB6_22
.LBB6_45:
	s_and_not1_b32 vcc_lo, exec_lo, s23
	s_waitcnt lgkmcnt(0)
	buffer_gl1_inv
	buffer_gl0_inv
	s_cbranch_vccnz .LBB6_55
; %bb.46:
	s_load_b128 s[4:7], s[0:1], 0x38
	s_add_u32 s23, s12, 0x48
	s_addc_u32 s24, s13, 0
	s_and_b32 s1, s20, 0xff
	s_lshl_b32 s2, s34, 8
	s_and_b32 s12, s33, 0xff
	s_lshl_b32 s13, s22, 8
	s_or_b32 s1, s1, s2
	s_or_b32 s2, s12, s13
	s_and_b32 s12, s21, 0xff
	s_lshl_b32 s13, s30, 8
	s_and_b32 s10, s10, 0xff
	s_lshl_b32 s20, s31, 8
	s_or_b32 s12, s12, s13
	s_or_b32 s10, s10, s20
	v_cmp_eq_u32_e64 s0, 0, v0
	v_mov_b32_e32 v0, 0
	s_mov_b32 s3, 0
	s_and_b32 s1, s1, 0xffff
	s_lshl_b32 s2, s2, 16
	s_and_b32 s13, s12, 0xffff
	s_lshl_b32 s10, s10, 16
	s_mov_b64 s[8:9], 0
	s_or_b32 s12, s1, s2
	s_or_b32 s13, s13, s10
	s_mov_b32 s2, s3
	s_branch .LBB6_49
.LBB6_47:                               ;   in Loop: Header=BB6_49 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
.LBB6_48:                               ;   in Loop: Header=BB6_49 Depth=1
	s_add_u32 s8, s8, 1
	s_addc_u32 s9, s9, 0
	s_waitcnt lgkmcnt(0)
	s_add_u32 s6, s6, 4
	s_addc_u32 s7, s7, 0
	s_add_u32 s4, s4, 4
	s_addc_u32 s5, s5, 0
	s_add_u32 s14, s14, 4
	s_addc_u32 s15, s15, 0
	s_add_u32 s16, s16, 4
	s_addc_u32 s17, s17, 0
	s_add_u32 s18, s18, 4
	s_addc_u32 s19, s19, 0
	s_add_i32 s2, s2, 24
	s_cmp_eq_u32 s11, s8
	s_cbranch_scc1 .LBB6_55
.LBB6_49:                               ; =>This Inner Loop Header: Depth=1
	s_lshl_b32 s1, s8, 3
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b64 s[20:21], s[12:13], s1
	s_bitcmp0_b32 s20, 0
	s_cbranch_scc1 .LBB6_48
; %bb.50:                               ;   in Loop: Header=BB6_49 Depth=1
	s_and_saveexec_b32 s10, s0
	s_cbranch_execz .LBB6_47
; %bb.51:                               ;   in Loop: Header=BB6_49 Depth=1
	s_mov_b32 s20, exec_lo
	s_mov_b32 s1, exec_lo
	v_mbcnt_lo_u32_b32 v1, s20, 0
                                        ; implicit-def: $vgpr2
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_eq_u32_e32 0, v1
	s_cbranch_execz .LBB6_53
; %bb.52:                               ;   in Loop: Header=BB6_49 Depth=1
	s_bcnt1_i32_b32 s20, s20
	s_delay_alu instid0(SALU_CYCLE_1)
	v_mov_b32_e32 v2, s20
	s_waitcnt lgkmcnt(0)
	global_atomic_add_u32 v2, v0, v2, s[6:7] glc
.LBB6_53:                               ;   in Loop: Header=BB6_49 Depth=1
	s_or_b32 exec_lo, exec_lo, s1
	s_waitcnt lgkmcnt(0)
	global_load_b32 v3, v0, s[4:5]
	s_waitcnt vmcnt(1)
	v_readfirstlane_b32 s1, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v1, s1, v1
	s_waitcnt vmcnt(0)
	v_add_nc_u32_e32 v2, -1, v3
	v_cmp_eq_u32_e32 vcc_lo, v1, v2
	s_and_b32 exec_lo, exec_lo, vcc_lo
	s_cbranch_execz .LBB6_47
; %bb.54:                               ;   in Loop: Header=BB6_49 Depth=1
	s_clause 0x1
	global_load_b32 v1, v0, s[16:17]
	global_load_b32 v2, v0, s[14:15]
	s_lshl_b64 s[20:21], s[2:3], 2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_4) | instid1(VALU_DEP_1)
	s_add_u32 s20, s23, s20
	s_addc_u32 s21, s24, s21
	global_load_b32 v3, v0, s[20:21]
	s_waitcnt vmcnt(2)
	v_max_f32_e32 v1, v1, v1
	v_max_f32_e32 v1, 1.0, v1
	s_waitcnt vmcnt(1)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_scale_f32 v4, null, v1, v1, v2
	v_div_scale_f32 v7, vcc_lo, v2, v1, v2
	v_rcp_f32_e32 v5, v4
	s_waitcnt_depctr 0xfff
	v_fma_f32 v6, -v4, v5, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v5, v6, v5
	v_mul_f32_e32 v6, v7, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v8, -v4, v6, v7
	v_fmac_f32_e32 v6, v8, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v4, -v4, v6, v7
	v_div_fmas_f32 v4, v4, v5, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v1, v4, v1, v2
	s_waitcnt vmcnt(0)
	v_add_f32_e32 v1, v3, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v1, 0, v1
	v_mul_f32_e32 v2, 0x4f800000, v1
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v1, v1, v2, vcc_lo
	v_sqrt_f32_e32 v2, v1
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v3, -1, v2
	v_add_nc_u32_e32 v4, 1, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v5, -v3, v2, v1
	v_fma_f32 v6, -v4, v2, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s1, 0, v5
	v_cndmask_b32_e64 v2, v2, v3, s1
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_lt_f32_e64 s1, 0, v6
	v_cndmask_b32_e64 v2, v2, v4, s1
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, 0x37800000, v2
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v1, 0x260
	s_delay_alu instid0(VALU_DEP_2)
	v_cndmask_b32_e32 v1, v2, v1, vcc_lo
	s_clause 0x2
	global_store_b32 v0, v1, s[18:19]
	global_store_b32 v0, v0, s[14:15]
	global_store_b32 v0, v0, s[6:7]
	s_branch .LBB6_47
.LBB6_55:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
		.amdhsa_group_segment_fixed_size 8192
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 328
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 18
		.amdhsa_next_free_sgpr 38
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 19
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end6:
	.size	_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi, .Lfunc_end6-_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
                                        ; -- End function
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.num_vgpr, 18
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.num_agpr, 0
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.numbered_sgpr, 38
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.private_seg_size, 0
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.uses_vcc, 1
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.uses_flat_scratch, 0
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.has_dyn_sized_stack, 0
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.has_recursion, 0
	.set _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 2312
; TotalNumSgprs: 40
; NumVgprs: 18
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 8192 bytes/workgroup (compile time only)
; SGPRBlocks: 4
; VGPRBlocks: 2
; NumSGPRsForWavesPerEU: 40
; NumVGPRsForWavesPerEU: 18
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii ; -- Begin function _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
	.globl	_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
	.p2align	8
	.type	_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii,@function
_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii: ; @_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
; %bb.0:
	s_load_b64 s[36:37], s[0:1], 0x58
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s37
	s_cbranch_scc1 .LBB7_123
; %bb.1:
	s_mov_b32 s34, s15
	s_clause 0x3
	s_load_b32 s47, s[0:1], 0x10
	s_load_b128 s[28:31], s[0:1], 0x0
	s_load_b512 s[12:27], s[0:1], 0x18
	s_load_b32 s33, s[0:1], 0x60
	v_dual_mov_b32 v26, 0 :: v_dual_lshlrev_b32 v33, 2, v0
	v_cmp_eq_u32_e64 s2, 0, v0
	v_cmp_gt_u32_e64 s0, 0x80, v0
	v_cmp_gt_u32_e64 s1, 64, v0
	s_delay_alu instid0(VALU_DEP_4)
	v_or_b32_e32 v34, 0x8000, v33
	v_cmp_gt_u32_e64 s3, 32, v0
	v_cmp_gt_u32_e64 s4, 16, v0
	v_cmp_gt_u32_e64 s5, 8, v0
	v_cmp_gt_u32_e64 s6, 4, v0
	v_cmp_gt_u32_e64 s7, 2, v0
	v_add_nc_u32_e64 v35, 0x9400, 0
	v_dual_mov_b32 v25, -1.0 :: v_dual_add_nc_u32 v36, 0x8400, v33
	v_add_nc_u32_e32 v37, 0x400, v34
	v_add_nc_u32_e32 v38, 0x800, v34
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s47, 1
	v_add_nc_u32_e32 v39, 0xc00, v34
	s_cselect_b32 s46, -1, 0
	s_add_i32 s47, s47, -1
	s_cmp_eq_u32 s36, 0
	v_add_nc_u32_e32 v40, 0x1000, v34
	s_cselect_b32 s8, -1, 0
	s_cmp_lg_u32 s36, 0
	s_mov_b32 s39, 0
	s_cselect_b32 s36, -1, 0
	s_add_u32 s48, s30, 16
	s_addc_u32 s49, s31, 0
	s_branch .LBB7_6
.LBB7_2:                                ;   in Loop: Header=BB7_6 Depth=1
	s_ashr_i32 s35, s34, 31
	v_mov_b32_e32 v1, s9
	s_lshl_b64 s[40:41], s[34:35], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s40, s26, s40
	s_addc_u32 s41, s27, s41
	global_store_d16_hi_b16 v26, v1, s[40:41]
.LBB7_3:                                ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
.LBB7_4:                                ;   in Loop: Header=BB7_6 Depth=1
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
.LBB7_5:                                ;   in Loop: Header=BB7_6 Depth=1
	s_add_i32 s34, s34, s33
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s34, s37
	s_cbranch_scc1 .LBB7_123
.LBB7_6:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_8 Depth 2
                                        ;     Child Loop BB7_23 Depth 2
                                        ;     Child Loop BB7_84 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s46
	s_mov_b32 s38, s39
	s_cbranch_vccnz .LBB7_10
; %bb.7:                                ;   in Loop: Header=BB7_6 Depth=1
	s_mov_b32 s9, 0
	s_mov_b32 s10, s47
.LBB7_8:                                ;   Parent Loop BB7_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s11, s9, s10
	s_add_i32 s11, s11, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s11, s11, 1
	s_mul_i32 s38, s11, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[40:41], s[38:39], 2
	s_add_u32 s40, s48, s40
	s_addc_u32 s41, s49, s41
	s_add_i32 s38, s11, -1
	global_load_b32 v1, v26, s[40:41]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s35, v1
	s_cmp_gt_i32 s35, s34
	s_cselect_b32 s10, s38, s10
	s_cselect_b32 s9, s9, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s9, s10
	s_cbranch_scc1 .LBB7_8
; %bb.9:                                ;   in Loop: Header=BB7_6 Depth=1
	s_mul_i32 s38, s9, 6
.LBB7_10:                               ;   in Loop: Header=BB7_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[38:39], 2
	s_add_u32 s10, s30, s10
	s_addc_u32 s11, s31, s11
	global_load_b96 v[19:21], v26, s[10:11]
	s_waitcnt vmcnt(0)
	v_cmp_lt_i32_e32 vcc_lo, 0x1000, v21
	v_readfirstlane_b32 s50, v19
	v_readfirstlane_b32 s51, v20
	s_cbranch_vccnz .LBB7_5
; %bb.11:                               ;   in Loop: Header=BB7_6 Depth=1
	global_load_b64 v[31:32], v26, s[10:11] offset:16
	s_lshl_b64 s[40:41], s[38:39], 3
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s10, v32
	s_ashr_i32 s11, s10, 31
	s_mul_i32 s42, s10, 24
	s_add_u32 s44, s28, s40
	s_addc_u32 s45, s29, s41
	s_ashr_i32 s43, s42, 31
	s_clause 0x1
	global_load_b128 v[17:20], v26, s[44:45] offset:16
	global_load_b128 v[1:4], v26, s[44:45]
	s_lshl_b64 s[40:41], s[42:43], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s40, s12, s40
	s_addc_u32 s41, s13, s41
	s_lshl_b64 s[42:43], s[10:11], 2
	s_clause 0x3
	global_load_b64 v[27:28], v26, s[44:45] offset:32
	global_load_b128 v[5:8], v26, s[40:41]
	global_load_b96 v[22:24], v26, s[40:41] offset:60
	global_load_b128 v[9:12], v26, s[40:41] offset:44
	s_add_u32 s10, s14, s42
	s_addc_u32 s11, s15, s43
	s_clause 0x2
	global_load_b64 v[29:30], v26, s[40:41] offset:16
	global_load_b128 v[13:16], v26, s[40:41] offset:28
	global_load_b32 v32, v26, s[10:11]
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB7_19
; %bb.12:                               ;   in Loop: Header=BB7_6 Depth=1
	s_ashr_i32 s35, s34, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[52:53], s[34:35], 2
	s_lshl_b64 s[54:55], s[34:35], 1
	s_add_u32 s56, s16, s42
	s_addc_u32 s57, s17, s43
	s_add_u32 s58, s18, s42
	s_addc_u32 s59, s19, s43
	s_waitcnt vmcnt(8)
	v_add_co_u32 v41, vcc_lo, v17, s52
	s_add_u32 s60, s24, s42
	s_addc_u32 s61, s25, s43
	v_add_co_ci_u32_e64 v42, null, s53, v18, vcc_lo
	v_add_co_u32 v46, vcc_lo, v19, s54
	global_load_b32 v50, v26, s[60:61]
	v_add_co_ci_u32_e64 v47, null, s55, v20, vcc_lo
	s_waitcnt vmcnt(7)
	v_add_co_u32 v48, vcc_lo, v27, s52
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, s53, v28, vcc_lo
	s_clause 0x1
	global_load_b32 v45, v26, s[56:57]
	global_load_b32 v44, v26, s[58:59]
	flat_load_b32 v42, v[41:42]
	flat_load_u16 v43, v[46:47]
	flat_load_b32 v41, v[48:49]
	s_waitcnt vmcnt(5)
	v_cmp_ne_u32_e32 vcc_lo, s34, v50
	s_cbranch_vccnz .LBB7_14
; %bb.13:                               ;   in Loop: Header=BB7_6 Depth=1
	v_dual_sub_f32 v46, 1.0, v6 :: v_dual_sub_f32 v47, 1.0, v7
	s_add_u32 s52, s22, s42
	s_addc_u32 s53, s23, s43
	s_add_u32 s54, s20, s42
	s_waitcnt vmcnt(3)
	v_dual_fmac_f32 v46, v6, v45 :: v_dual_fmac_f32 v47, v7, v44
	s_addc_u32 s55, s21, s43
	s_clause 0x1
	global_store_b32 v26, v46, s[54:55]
	global_store_b32 v26, v47, s[52:53]
.LBB7_14:                               ;   in Loop: Header=BB7_6 Depth=1
	s_waitcnt vmcnt(4)
	v_dual_max_f32 v45, v45, v45 :: v_dual_max_f32 v46, v30, v30
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_dual_max_f32 v44, v44, v44 :: v_dual_max_f32 v41, v41, v41
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_max_f32 v12, v12, v12 :: v_dual_max_f32 v45, v45, v46
	v_dual_max_f32 v44, v44, v46 :: v_dual_lshlrev_b32 v43, 16, v43
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_div_scale_f32 v46, null, v45, v45, v42
	v_div_scale_f32 v47, null, v44, v44, v43
	v_div_scale_f32 v52, vcc_lo, v42, v45, v42
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_rcp_f32_e32 v48, v46
	v_rcp_f32_e32 v49, v47
	s_waitcnt_depctr 0xfff
	v_fma_f32 v50, -v46, v48, 1.0
	v_fma_f32 v51, -v47, v49, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_dual_fmac_f32 v48, v50, v48 :: v_dual_fmac_f32 v49, v51, v49
	v_div_scale_f32 v50, s9, v43, v44, v43
	v_mul_f32_e32 v51, v52, v48
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v54, -v46, v51, v52
	v_fmac_f32_e32 v51, v54, v48
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v46, -v46, v51, v52
	v_div_fmas_f32 v46, v46, v48, v51
	s_mov_b32 vcc_lo, s9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v42, v46, v45, v42
	v_dual_mul_f32 v53, v50, v49 :: v_dual_add_f32 v42, v8, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v55, -v47, v53, v50
	v_dual_max_f32 v42, 0, v42 :: v_dual_fmac_f32 v53, v55, v49
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v47, -v47, v53, v50
	v_div_fmas_f32 v47, v47, v49, v53
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v42
	v_div_fixup_f32 v43, v47, v44, v43
	v_mul_f32_e32 v44, 0x4f800000, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v42, v42, v44, vcc_lo
	v_sqrt_f32_e32 v44, v42
	s_waitcnt_depctr 0xfff
	v_dual_add_f32 v43, v8, v43 :: v_dual_add_nc_u32 v46, -1, v44
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_max_f32 v43, 0, v43 :: v_dual_add_nc_u32 v48, 1, v44
	v_fma_f32 v50, -v46, v44, v42
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_mul_f32_e32 v45, 0x4f800000, v43
	v_cmp_gt_f32_e64 s9, 0xf800000, v43
	v_fma_f32 v52, -v48, v44, v42
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cmp_ge_f32_e64 s10, 0, v50
	v_cndmask_b32_e64 v43, v43, v45, s9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v44, v44, v46, s10
	v_sqrt_f32_e32 v45, v43
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v47, -1, v45
	v_add_nc_u32_e32 v49, 1, v45
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v51, -v47, v45, v43
	v_fma_f32 v53, -v49, v45, v43
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s10, 0, v51
	v_cndmask_b32_e64 v45, v45, v47, s10
	v_cmp_lt_f32_e64 s10, 0, v52
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v44, v44, v48, s10
	v_cmp_lt_f32_e64 s10, 0, v53
	v_mul_f32_e32 v46, 0x37800000, v44
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_cndmask_b32_e32 v44, v44, v46, vcc_lo
	v_mul_f32_e32 v46, v16, v32
	v_cndmask_b32_e64 v45, v45, v49, s10
	v_cmp_class_f32_e64 vcc_lo, v42, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_mul_f32 v47, 0x37800000, v45 :: v_dual_cndmask_b32 v42, v44, v42
	v_cmp_class_f32_e64 vcc_lo, v43, 0x260
	v_max_f32_e32 v15, v15, v15
	v_cndmask_b32_e64 v45, v45, v47, s9
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v22, v22, v42
	v_dual_max_f32 v44, v15, v46 :: v_dual_cndmask_b32 v43, v45, v43
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v23, v23, v43
	v_max3_f32 v23, v22, v23, v44
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v22, v41, v15 :: v_dual_min_f32 v23, v23, v12
	v_cmp_ngt_f32_e32 vcc_lo, v23, v22
	v_max_f32_e32 v41, v23, v23
                                        ; implicit-def: $vgpr23
	s_and_saveexec_b32 s9, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_xor_b32 s9, exec_lo, s9
; %bb.15:                               ;   in Loop: Header=BB7_6 Depth=1
	v_sub_f32_e32 v23, 1.0, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v22, v23, v22
	v_max_f32_e32 v23, v41, v22
                                        ; implicit-def: $vgpr22
                                        ; implicit-def: $vgpr41
; %bb.16:                               ;   in Loop: Header=BB7_6 Depth=1
	s_and_not1_saveexec_b32 s9, s9
; %bb.17:                               ;   in Loop: Header=BB7_6 Depth=1
	v_add_f32_e32 v11, 1.0, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v11, v11, v22
	v_min_f32_e32 v23, v41, v11
; %bb.18:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v11, v23, v23
	v_maxmin_f32 v11, v11, v15, v12
	ds_store_2addr_b32 v35, v11, v24 offset1:4
.LBB7_19:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v24, v26 offset:37888
	v_sub_nc_u32_e32 v11, s34, v31
	v_cmp_lt_i32_e64 s9, v0, v21
	v_dual_mov_b32 v31, 0 :: v_dual_mov_b32 v42, 0
	v_dual_mov_b32 v41, 0 :: v_dual_mov_b32 v44, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_mul_lo_u32 v15, v21, v11
	v_mov_b32_e32 v43, 0
	s_and_saveexec_b32 s11, s9
	s_cbranch_execz .LBB7_45
; %bb.20:                               ;   in Loop: Header=BB7_6 Depth=1
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_3) | instid1(VALU_DEP_3)
	v_dual_mov_b32 v31, 0 :: v_dual_add_nc_u32 v22, v0, v15
	s_waitcnt lgkmcnt(0)
	v_max_f32_e64 v45, -v24, -v24
	v_dual_max_f32 v46, v24, v24 :: v_dual_mov_b32 v47, v33
	v_ashrrev_i32_e32 v23, 31, v22
	v_dual_mov_b32 v41, 0 :: v_dual_mov_b32 v42, 0
	v_dual_mov_b32 v43, 0 :: v_dual_mov_b32 v44, 0
	s_delay_alu instid0(VALU_DEP_3)
	v_lshlrev_b64 v[11:12], 1, v[22:23]
	v_lshlrev_b64 v[22:23], 2, v[22:23]
	v_mov_b32_e32 v48, v0
	s_mov_b32 s35, 0
	s_branch .LBB7_23
.LBB7_21:                               ;   in Loop: Header=BB7_23 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_max_f32 v51, v49, v49 :: v_dual_and_b32 v52, 0x7fffffff, v50
	v_cmp_gt_f32_e64 s38, |v49|, v24
	v_dual_fmac_f32 v41, v49, v49 :: v_dual_fmac_f32 v42, v50, v50
	v_maxmin_f32 v51, v51, v45, v46
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v52
	v_cndmask_b32_e64 v53, 0, 1.0, s38
	v_cmp_class_f32_e64 s38, v49, 0x1f8
	v_add_f32_e32 v49, 1.0, v44
	ds_store_2addr_stride64_b32 v47, v51, v50 offset1:64
	v_add_f32_e32 v43, v43, v53
	s_and_b32 vcc_lo, s38, vcc_lo
	v_dual_fmac_f32 v31, v51, v51 :: v_dual_cndmask_b32 v44, v49, v44
.LBB7_22:                               ;   in Loop: Header=BB7_23 Depth=2
	s_or_b32 exec_lo, exec_lo, s10
	v_add_nc_u32_e32 v48, 0x100, v48
	v_add_co_u32 v11, vcc_lo, 0x200, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v12, null, 0, v12, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v48, v21
	v_add_co_u32 v22, s10, 0x400, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v23, null, 0, v23, s10
	v_add_nc_u32_e32 v47, 0x400, v47
	s_or_b32 s35, vcc_lo, s35
	s_and_not1_b32 exec_lo, exec_lo, s35
	s_cbranch_execz .LBB7_44
.LBB7_23:                               ;   Parent Loop BB7_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v49, v15, v48
	s_mov_b32 s10, exec_lo
	v_cmpx_gt_i32_e64 s50, v49
	s_cbranch_execz .LBB7_22
; %bb.24:                               ;   in Loop: Header=BB7_23 Depth=2
	s_mov_b32 s53, -1
	s_mov_b32 s38, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s52, 0
                                        ; implicit-def: $vgpr49
	s_cbranch_scc0 .LBB7_33
; %bb.25:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_b32 vcc_lo, exec_lo, s53
	s_cbranch_vccnz .LBB7_36
.LBB7_26:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccz .LBB7_37
.LBB7_27:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB7_29
.LBB7_28:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v22
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v23, vcc_lo
	flat_load_b32 v49, v[49:50]
.LBB7_29:                               ;   in Loop: Header=BB7_23 Depth=2
	s_mov_b32 s53, -1
	s_mov_b32 s38, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s52, 0
                                        ; implicit-def: $vgpr50
	s_cbranch_scc0 .LBB7_38
; %bb.30:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_b32 vcc_lo, exec_lo, s53
	s_cbranch_vccnz .LBB7_41
.LBB7_31:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccz .LBB7_42
.LBB7_32:                               ;   in Loop: Header=BB7_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB7_21
	s_branch .LBB7_43
.LBB7_33:                               ;   in Loop: Header=BB7_23 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s52, -1
                                        ; implicit-def: $vgpr49
	s_cbranch_scc0 .LBB7_35
; %bb.34:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v12, vcc_lo
	s_mov_b32 s52, 0
	flat_load_u16 v49, v[49:50]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v49, 16, v49
.LBB7_35:                               ;   in Loop: Header=BB7_23 Depth=2
	s_branch .LBB7_26
.LBB7_36:                               ;   in Loop: Header=BB7_23 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s38, -1
	s_cselect_b32 s52, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccnz .LBB7_27
.LBB7_37:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v12, vcc_lo
	flat_load_u16 v49, v[49:50]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v49, v49
	s_cbranch_execz .LBB7_28
	s_branch .LBB7_29
.LBB7_38:                               ;   in Loop: Header=BB7_23 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s52, -1
                                        ; implicit-def: $vgpr50
	s_cbranch_scc0 .LBB7_40
; %bb.39:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v12, vcc_lo
	s_mov_b32 s52, 0
	flat_load_u16 v50, v[50:51]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v50, 16, v50
.LBB7_40:                               ;   in Loop: Header=BB7_23 Depth=2
	s_branch .LBB7_31
.LBB7_41:                               ;   in Loop: Header=BB7_23 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s38, -1
	s_cselect_b32 s52, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccnz .LBB7_32
.LBB7_42:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v12, vcc_lo
	flat_load_u16 v50, v[50:51]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v50, v50
	s_cbranch_execnz .LBB7_21
.LBB7_43:                               ;   in Loop: Header=BB7_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v22
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v23, vcc_lo
	flat_load_b32 v50, v[50:51]
	s_branch .LBB7_21
.LBB7_44:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s35
.LBB7_45:                               ;   in Loop: Header=BB7_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s11
	ds_store_2addr_stride64_b32 v34, v31, v41 offset1:4
	ds_store_2addr_stride64_b32 v34, v42, v43 offset0:8 offset1:12
	ds_store_b32 v34, v44 offset:4096
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s0
	s_cbranch_execz .LBB7_47
; %bb.46:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v34 offset1:2
	ds_load_2addr_stride64_b32 v[11:12], v34 offset0:4 offset1:6
	ds_load_2addr_stride64_b32 v[22:23], v34 offset0:8 offset1:10
	ds_load_2addr_stride64_b32 v[41:42], v34 offset0:12 offset1:14
	ds_load_2addr_stride64_b32 v[43:44], v34 offset0:16 offset1:18
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_47:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s1
	s_cbranch_execz .LBB7_49
; %bb.48:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v34 offset1:1
	ds_load_2addr_stride64_b32 v[11:12], v34 offset0:4 offset1:5
	ds_load_2addr_stride64_b32 v[22:23], v34 offset0:8 offset1:9
	ds_load_2addr_stride64_b32 v[41:42], v34 offset0:12 offset1:13
	ds_load_2addr_stride64_b32 v[43:44], v34 offset0:16 offset1:17
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_49:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s3
	s_cbranch_execz .LBB7_51
; %bb.50:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[3:4], v34 offset1:32
	ds_load_2addr_b32 v[11:12], v37 offset1:32
	ds_load_2addr_b32 v[22:23], v38 offset1:32
	ds_load_2addr_b32 v[41:42], v39 offset1:32
	ds_load_2addr_b32 v[43:44], v40 offset1:32
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_51:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB7_53
; %bb.52:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[3:4], v34 offset1:16
	ds_load_2addr_b32 v[11:12], v37 offset1:16
	ds_load_2addr_b32 v[22:23], v38 offset1:16
	ds_load_2addr_b32 v[41:42], v39 offset1:16
	ds_load_2addr_b32 v[43:44], v40 offset1:16
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_53:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB7_55
; %bb.54:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[3:4], v34 offset1:8
	ds_load_2addr_b32 v[11:12], v37 offset1:8
	ds_load_2addr_b32 v[22:23], v38 offset1:8
	ds_load_2addr_b32 v[41:42], v39 offset1:8
	ds_load_2addr_b32 v[43:44], v40 offset1:8
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_55:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB7_57
; %bb.56:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[3:4], v34 offset1:4
	ds_load_2addr_b32 v[11:12], v37 offset1:4
	ds_load_2addr_b32 v[22:23], v38 offset1:4
	ds_load_2addr_b32 v[41:42], v39 offset1:4
	ds_load_2addr_b32 v[43:44], v40 offset1:4
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_57:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB7_59
; %bb.58:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[3:4], v34 offset1:2
	ds_load_2addr_b32 v[11:12], v37 offset1:2
	ds_load_2addr_b32 v[22:23], v38 offset1:2
	ds_load_2addr_b32 v[41:42], v39 offset1:2
	ds_load_2addr_b32 v[43:44], v40 offset1:2
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v3, v4, v3
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v4, v12, v11 :: v_dual_add_f32 v11, v23, v22
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v12, v42, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v22, v44, v43
	ds_store_2addr_stride64_b32 v34, v3, v4 offset1:4
	ds_store_2addr_stride64_b32 v34, v11, v12 offset0:8 offset1:12
	ds_store_b32 v34, v22 offset:4096
.LBB7_59:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB7_61
; %bb.60:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v34 offset1:4
	ds_load_b32 v11, v26 offset:32772
	ds_load_b32 v12, v34 offset:4096
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v3, v11, v3
	ds_store_b32 v34, v3
	ds_load_b32 v3, v26 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v34, v3 offset:1024
	ds_load_b32 v11, v26 offset:34820
	ds_load_2addr_stride64_b32 v[3:4], v34 offset0:8 offset1:12
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v11, v3
	ds_store_b32 v34, v3 offset:2048
	ds_load_b32 v3, v26 offset:35844
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v34, v3 offset:3072
	ds_load_b32 v3, v26 offset:36868
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v12
	ds_store_b32 v34, v3 offset:4096
.LBB7_61:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	v_sub_nc_u32_e32 v3, s50, v15
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_min_i32_e32 v3, v21, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cvt_f32_i32_e32 v3, v3
	v_max_f32_e32 v3, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v4, null, v3, v3, 1.0
	v_rcp_f32_e32 v11, v4
	s_waitcnt_depctr 0xfff
	v_fma_f32 v12, -v4, v11, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v11, v12, v11
	v_div_scale_f32 v12, vcc_lo, 1.0, v3, 1.0
	v_mul_f32_e32 v22, v12, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v23, -v4, v22, v12
	v_fmac_f32_e32 v22, v23, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v4, -v4, v22, v12
	v_div_fmas_f32 v4, v4, v11, v22
	s_delay_alu instid0(VALU_DEP_1)
	v_div_fixup_f32 v31, v4, v3, 1.0
	s_and_saveexec_b32 s38, s2
	s_cbranch_execz .LBB7_79
; %bb.62:                               ;   in Loop: Header=BB7_6 Depth=1
	global_load_b64 v[3:4], v26, s[44:45] offset:40
	ds_load_b32 v11, v26 offset:36864
	s_mov_b32 s10, -1
	s_waitcnt lgkmcnt(0)
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v11
	s_cbranch_vccz .LBB7_64
; %bb.63:                               ;   in Loop: Header=BB7_6 Depth=1
	s_lshl_b32 s10, s34, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s11, s10, 31
	s_lshl_b64 s[10:11], s[10:11], 2
	s_waitcnt vmcnt(0)
	v_add_co_u32 v11, vcc_lo, v3, s10
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v12, null, s11, v4, vcc_lo
	s_mov_b32 s10, 0
	flat_store_b64 v[11:12], v[25:26]
	ds_store_b32 v26, v25 offset:37892
.LBB7_64:                               ;   in Loop: Header=BB7_6 Depth=1
	v_mov_b32_e32 v11, 0
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccnz .LBB7_78
; %bb.65:                               ;   in Loop: Header=BB7_6 Depth=1
	s_ashr_i32 s35, s34, 31
	v_mul_f32_e32 v16, v16, v32
	s_lshl_b64 s[44:45], s[34:35], 2
	s_lshl_b64 s[10:11], s[34:35], 1
	v_add_co_u32 v11, vcc_lo, v17, s44
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v12, null, s45, v18, vcc_lo
	s_add_u32 s42, s16, s42
	s_addc_u32 s43, s17, s43
	global_load_b32 v42, v26, s[42:43]
	flat_load_b32 v43, v[11:12]
	global_load_b32 v44, v26, s[40:41] offset:72
	v_add_co_u32 v17, vcc_lo, v19, s10
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v18, null, s11, v20, vcc_lo
	ds_load_2addr_stride64_b32 v[22:23], v26 offset0:128 offset1:132
	v_sub_f32_e32 v19, 1.0, v6
	v_max_f32_e32 v20, v30, v30
	flat_load_u16 v41, v[17:18]
	s_waitcnt lgkmcnt(1)
	v_mul_f32_e32 v45, v31, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v22, v19, v45
	s_waitcnt vmcnt(2)
	v_fmac_f32_e32 v22, v6, v43
	v_fmac_f32_e32 v19, v6, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v6, v19, v20
	v_div_scale_f32 v30, null, v6, v6, v22
	v_div_scale_f32 v43, vcc_lo, v22, v6, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v42, v30
	s_waitcnt_depctr 0xfff
	v_fma_f32 v19, -v30, v42, 1.0
	v_fmac_f32_e32 v42, v19, v42
	ds_load_2addr_stride64_b32 v[19:20], v26 offset0:136 offset1:140
	v_mul_f32_e32 v46, v43, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v47, -v30, v46, v43
	v_fmac_f32_e32 v46, v47, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_fma_f32 v30, -v30, v46, v43
	s_waitcnt vmcnt(1) lgkmcnt(0)
	v_fmac_f32_e32 v44, v31, v19
	v_div_fmas_f32 v19, v30, v42, v46
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v30, 0, v44
	v_div_fixup_f32 v6, v19, v6, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v19, 0x4f800000, v30
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v30
	v_dual_add_f32 v6, v8, v6 :: v_dual_cndmask_b32 v19, v30, v19
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_add_f32_e32 v30, v29, v6
	v_sqrt_f32_e32 v42, v19
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v43, null, v30, v30, v45
	v_rcp_f32_e32 v44, v43
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v46, -1, v42
	v_add_nc_u32_e32 v47, 1, v42
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v48, -v46, v42, v19
	v_fma_f32 v49, -v47, v42, v19
	v_fma_f32 v50, -v43, v44, 1.0
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cmp_ge_f32_e64 s10, 0, v48
	v_cmp_lt_f32_e64 s11, 0, v49
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fmac_f32_e32 v44, v50, v44
	v_cndmask_b32_e64 v42, v42, v46, s10
	v_div_scale_f32 v46, s10, v45, v30, v45
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v42, v42, v47, s11
	v_dual_mul_f32 v47, v46, v44 :: v_dual_mul_f32 v48, 0x37800000, v42
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v49, -v43, v47, v46
	v_cndmask_b32_e32 v42, v42, v48, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v19, 0x260
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fmac_f32_e32 v47, v49, v44
	v_cndmask_b32_e32 v19, v42, v19, vcc_lo
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_fma_f32 v32, -v43, v47, v46
	s_mov_b32 vcc_lo, s10
	s_mov_b32 s10, exec_lo
	v_max_f32_e32 v16, v19, v16
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_div_fmas_f32 v19, v32, v44, v47
	v_mul_f32_e32 v13, v13, v16
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_3)
	v_div_fixup_f32 v19, v19, v30, v45
	v_mov_b32_e32 v16, 1.0
	v_mul_f32_e32 v30, v13, v13
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_nle_f32_e32 v19, v30
	s_cbranch_execz .LBB7_67
; %bb.66:                               ;   in Loop: Header=BB7_6 Depth=1
	v_add_f32_e32 v16, v29, v19
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v16, 0, v16
	v_mul_f32_e32 v19, 0x4b800000, v16
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v16
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v16, v16, v19, vcc_lo
	v_rsq_f32_e32 v16, v16
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v19, 0x45800000, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v16, v16, v19, vcc_lo
	v_mul_f32_e32 v16, v13, v16
.LBB7_67:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	v_dual_mul_f32 v19, v31, v23 :: v_dual_max_f32 v30, v8, v8
	v_sub_f32_e32 v13, 1.0, v7
	s_waitcnt vmcnt(0)
	v_dual_max_f32 v6, v6, v6 :: v_dual_lshlrev_b32 v23, 16, v41
	v_dual_add_f32 v29, v8, v22 :: v_dual_mul_f32 v20, v31, v20
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_3)
	v_mul_f32_e32 v13, v13, v19
	s_lshl_b32 s42, s34, 1
	v_max_f32_e32 v6, 0, v6
	s_ashr_i32 s43, s42, 31
	v_cmp_gt_f32_e64 s10, v20, v9
	v_fmac_f32_e32 v13, v7, v23
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v7, v29, v30 :: v_dual_add_f32 v8, v8, v13
	v_div_scale_f32 v23, null, v7, v7, v8
	v_div_scale_f32 v32, vcc_lo, v8, v7, v8
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v29, v23
	s_waitcnt_depctr 0xfff
	v_fma_f32 v30, -v23, v29, 1.0
	v_fmac_f32_e32 v29, v30, v29
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v30, v32, v29
	v_fma_f32 v41, -v23, v30, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v30, v41, v29
	v_fma_f32 v23, -v23, v30, v32
	v_mul_f32_e32 v32, 0x4b800000, v6
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_4) | instid1(VALU_DEP_2)
	v_div_fmas_f32 v23, v23, v29, v30
	ds_load_b32 v29, v26 offset:37904
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v6
	v_div_fixup_f32 v7, v23, v7, v8
	v_max_f32_e32 v8, v14, v14
	v_cmp_gt_f32_e64 s11, v7, v10
	v_max_f32_e32 v7, v16, v16
	s_and_b32 s10, s10, s11
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_cndmask_b32_e64 v9, 1.0, 0.5, s10
	v_cndmask_b32_e32 v6, v6, v32, vcc_lo
	s_lshl_b64 s[10:11], s[42:43], 2
	v_add_co_u32 v3, s10, v3, s10
	s_waitcnt lgkmcnt(0)
	v_mul_f32_e32 v9, v9, v29
	v_rsq_f32_e32 v6, v6
	v_min_f32_e32 v8, v7, v8
	v_add_co_ci_u32_e64 v4, null, s11, v4, s10
	v_readfirstlane_b32 s10, v19
	s_mov_b32 s11, exec_lo
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v7, 0x45800000, v6
	s_delay_alu instid0(VALU_DEP_1)
	v_dual_cndmask_b32 v7, v6, v7 :: v_dual_and_b32 v10, 0x7f800000, v13
	v_mul_f32_e32 v6, v8, v9
	flat_store_b64 v[3:4], v[6:7]
	flat_store_b32 v[11:12], v22
                                        ; implicit-def: $vgpr7
	v_cmpx_ne_u32_e32 0x7f800000, v10
	s_xor_b32 s11, exec_lo, s11
; %bb.68:                               ;   in Loop: Header=BB7_6 Depth=1
	v_bfe_u32 v7, v13, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v7, v13, v7, 0x7fff
                                        ; implicit-def: $vgpr13
; %bb.69:                               ;   in Loop: Header=BB7_6 Depth=1
	s_and_not1_saveexec_b32 s11, s11
; %bb.70:                               ;   in Loop: Header=BB7_6 Depth=1
	v_and_b32_e32 v7, 0xffff, v13
	v_or_b32_e32 v8, 0x10000, v13
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v7
	v_cndmask_b32_e32 v7, v8, v13, vcc_lo
; %bb.71:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	v_add_co_u32 v8, vcc_lo, v27, s44
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v9, null, s45, v28, vcc_lo
	s_and_not1_b32 vcc_lo, exec_lo, s36
	flat_store_d16_hi_b16 v[17:18], v7
	flat_store_b32 v[8:9], v24
	s_cbranch_vccnz .LBB7_77
; %bb.72:                               ;   in Loop: Header=BB7_6 Depth=1
	s_and_b32 s11, s10, 0x7f800000
	s_mov_b32 s35, -1
	s_cmp_eq_u32 s11, 0x7f800000
                                        ; implicit-def: $sgpr11
	s_cbranch_scc1 .LBB7_74
; %bb.73:                               ;   in Loop: Header=BB7_6 Depth=1
	s_bfe_u32 s11, s10, 0x10010
	s_mov_b32 s35, 0
	s_add_i32 s11, s10, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s11, 0x7fff
.LBB7_74:                               ;   in Loop: Header=BB7_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB7_76
; %bb.75:                               ;   in Loop: Header=BB7_6 Depth=1
	s_and_b32 s11, s10, 0xffff
	s_or_b32 s35, s10, 0x10000
	s_cmp_eq_u32 s11, 0
	s_cselect_b32 s11, s10, s35
.LBB7_76:                               ;   in Loop: Header=BB7_6 Depth=1
	s_add_i32 s42, s34, s37
	v_mov_b32_e32 v7, s11
	s_ashr_i32 s43, s42, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[42:43], s[42:43], 1
	s_add_u32 s10, s26, s42
	s_addc_u32 s11, s27, s43
	global_store_d16_hi_b16 v26, v7, s[10:11]
.LBB7_77:                               ;   in Loop: Header=BB7_6 Depth=1
	ds_store_b32 v26, v6 offset:37892
	flat_load_b32 v11, v[3:4] offset:4
.LBB7_78:                               ;   in Loop: Header=BB7_6 Depth=1
	global_load_b32 v10, v26, s[40:41] offset:24
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b64 v26, v[10:11] offset:37896
.LBB7_79:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s38
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v6, v26 offset:37892
	v_dual_mov_b32 v10, 0 :: v_dual_mov_b32 v9, 0
	s_waitcnt lgkmcnt(0)
	v_cmp_nle_f32_e32 vcc_lo, 0, v6
	s_cbranch_vccnz .LBB7_101
; %bb.80:                               ;   in Loop: Header=BB7_6 Depth=1
	v_dual_mov_b32 v9, 0 :: v_dual_mov_b32 v10, 0
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB7_100
; %bb.81:                               ;   in Loop: Header=BB7_6 Depth=1
	v_dual_mov_b32 v12, v33 :: v_dual_add_nc_u32 v7, v0, v15
	ds_load_b64 v[3:4], v26 offset:37896
	v_mul_f32_e64 v11, v6, -v5
	v_dual_mov_b32 v9, 0 :: v_dual_mov_b32 v10, 0
	v_ashrrev_i32_e32 v8, 31, v7
	v_mov_b32_e32 v13, v0
	s_mov_b32 s11, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_lshlrev_b64 v[5:6], 1, v[7:8]
	v_lshlrev_b64 v[7:8], 2, v[7:8]
	v_add_co_u32 v5, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v6, null, v2, v6, vcc_lo
	v_add_co_u32 v1, vcc_lo, v1, v7
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v2, null, v2, v8, vcc_lo
	s_branch .LBB7_84
.LBB7_82:                               ;   in Loop: Header=BB7_84 Depth=2
	v_sub_f32_e32 v7, v7, v8
	v_fma_f32 v8, v8, v8, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v7, v7, v7, v10
	v_cndmask_b32_e64 v9, v8, v9, s8
	s_delay_alu instid0(VALU_DEP_2)
	v_cndmask_b32_e64 v10, v7, v10, s8
.LBB7_83:                               ;   in Loop: Header=BB7_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s9
	v_add_nc_u32_e32 v13, 0x100, v13
	v_add_co_u32 v5, vcc_lo, 0x200, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v6, null, 0, v6, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v13, v21
	v_add_co_u32 v1, s9, 0x400, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v2, null, 0, v2, s9
	v_add_nc_u32_e32 v12, 0x400, v12
	s_or_b32 s11, vcc_lo, s11
	s_and_not1_b32 exec_lo, exec_lo, s11
	s_cbranch_execz .LBB7_99
.LBB7_84:                               ;   Parent Loop BB7_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v7, v15, v13
	s_mov_b32 s9, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s50, v7
	s_cbranch_execz .LBB7_83
; %bb.85:                               ;   in Loop: Header=BB7_84 Depth=2
	ds_load_2addr_stride64_b32 v[7:8], v12 offset1:64
	s_mov_b32 s42, -1
	s_mov_b32 s35, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s38, 0
	s_waitcnt lgkmcnt(0)
	v_dual_mul_f32 v14, v4, v7 :: v_dual_mul_f32 v7, v3, v8
	s_delay_alu instid0(VALU_DEP_1)
	v_fmac_f32_e32 v7, v11, v14
	s_cbranch_scc0 .LBB7_89
; %bb.86:                               ;   in Loop: Header=BB7_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB7_96
.LBB7_87:                               ;   in Loop: Header=BB7_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccz .LBB7_97
.LBB7_88:                               ;   in Loop: Header=BB7_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB7_82
	s_branch .LBB7_98
.LBB7_89:                               ;   in Loop: Header=BB7_84 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s38, -1
	s_cbranch_scc0 .LBB7_95
; %bb.90:                               ;   in Loop: Header=BB7_84 Depth=2
	v_and_b32_e32 v14, 0x7f800000, v7
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v14
                                        ; implicit-def: $vgpr14
	s_and_saveexec_b32 s38, vcc_lo
	s_xor_b32 s38, exec_lo, s38
; %bb.91:                               ;   in Loop: Header=BB7_84 Depth=2
	v_bfe_u32 v14, v7, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v14, v7, v14, 0x7fff
; %bb.92:                               ;   in Loop: Header=BB7_84 Depth=2
	s_and_not1_saveexec_b32 s38, s38
; %bb.93:                               ;   in Loop: Header=BB7_84 Depth=2
	v_and_b32_e32 v14, 0xffff, v7
	v_or_b32_e32 v16, 0x10000, v7
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v14
	v_cndmask_b32_e32 v14, v16, v7, vcc_lo
; %bb.94:                               ;   in Loop: Header=BB7_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s38
	s_mov_b32 s38, 0
	flat_store_d16_hi_b16 v[5:6], v14
.LBB7_95:                               ;   in Loop: Header=BB7_84 Depth=2
	s_branch .LBB7_87
.LBB7_96:                               ;   in Loop: Header=BB7_84 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s35, -1
	s_cselect_b32 s38, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB7_88
.LBB7_97:                               ;   in Loop: Header=BB7_84 Depth=2
	v_cvt_f16_f32_e32 v14, v7
	flat_store_b16 v[5:6], v14
	s_cbranch_execnz .LBB7_82
.LBB7_98:                               ;   in Loop: Header=BB7_84 Depth=2
	flat_store_b32 v[1:2], v7
	s_branch .LBB7_82
.LBB7_99:                               ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB7_100:                              ;   in Loop: Header=BB7_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s10
.LBB7_101:                              ;   in Loop: Header=BB7_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s36
	s_cbranch_vccnz .LBB7_4
; %bb.102:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_store_2addr_stride64_b32 v34, v10, v9 offset1:4
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s0
	s_cbranch_execz .LBB7_104
; %bb.103:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:2
	ds_load_b32 v3, v36 offset:512
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_104:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s1
	s_cbranch_execz .LBB7_106
; %bb.105:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:1
	ds_load_b32 v3, v36 offset:256
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_106:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s3
	s_cbranch_execz .LBB7_108
; %bb.107:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:32
	ds_load_b32 v3, v36 offset:128
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_108:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s4
	s_cbranch_execz .LBB7_110
; %bb.109:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:16
	ds_load_b32 v3, v36 offset:64
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_110:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s5
	s_cbranch_execz .LBB7_112
; %bb.111:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:8
	ds_load_b32 v3, v36 offset:32
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_112:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s6
	s_cbranch_execz .LBB7_114
; %bb.113:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:4
	ds_load_b32 v3, v36 offset:16
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_114:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s7
	s_cbranch_execz .LBB7_116
; %bb.115:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:2
	ds_load_b32 v3, v36 offset:8
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB7_116:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB7_118
; %bb.117:                              ;   in Loop: Header=BB7_6 Depth=1
	ds_load_b32 v3, v26 offset:32772
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v3, v1
	ds_store_b32 v34, v1
	ds_load_b32 v1, v26 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v34, v1 offset:1024
.LBB7_118:                              ;   in Loop: Header=BB7_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB7_3
; %bb.119:                              ;   in Loop: Header=BB7_6 Depth=1
	global_load_b32 v3, v26, s[40:41] offset:72
	ds_load_2addr_stride64_b32 v[1:2], v26 offset0:128 offset1:132
	s_mov_b32 s35, -1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_fma_f32 v2, v31, v2, v3
	v_max_f32_e32 v3, v3, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v1, v31, v1 :: v_dual_max_f32 v2, v2, v3
	v_max_f32_e32 v1, 0, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_scale_f32 v3, null, v2, v2, v1
	v_div_scale_f32 v6, vcc_lo, v1, v2, v1
	v_rcp_f32_e32 v4, v3
	s_waitcnt_depctr 0xfff
	v_fma_f32 v5, -v3, v4, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v4, v5, v4
	v_mul_f32_e32 v5, v6, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v7, -v3, v5, v6
	v_fmac_f32_e32 v5, v7, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v3, -v3, v5, v6
	v_div_fmas_f32 v3, v3, v4, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v1, v3, v2, v1
	v_mul_f32_e32 v2, 0x4f800000, v1
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v1, v1, v2, vcc_lo
	v_sqrt_f32_e32 v2, v1
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v3, -1, v2
	v_add_nc_u32_e32 v4, 1, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v5, -v3, v2, v1
	v_fma_f32 v6, -v4, v2, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s9, 0, v5
	v_cndmask_b32_e64 v2, v2, v3, s9
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_lt_f32_e64 s9, 0, v6
	v_cndmask_b32_e64 v2, v2, v4, s9
                                        ; implicit-def: $sgpr9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, 0x37800000, v2
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v1, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v1, v2, v1, vcc_lo
	v_and_b32_e32 v2, 0x7f800000, v1
	v_readfirstlane_b32 s11, v1
	s_delay_alu instid0(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0x7f800000, v2
	s_cbranch_vccnz .LBB7_121
; %bb.120:                              ;   in Loop: Header=BB7_6 Depth=1
	s_bfe_u32 s9, s11, 0x10010
	s_mov_b32 s35, 0
	s_add_i32 s9, s11, s9
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s9, 0x7fff
.LBB7_121:                              ;   in Loop: Header=BB7_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB7_2
; %bb.122:                              ;   in Loop: Header=BB7_6 Depth=1
	s_and_b32 s9, s11, 0xffff
	s_or_b32 s35, s11, 0x10000
	s_cmp_eq_u32 s9, 0
	s_cselect_b32 s9, s11, s35
	s_branch .LBB7_2
.LBB7_123:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
		.amdhsa_group_segment_fixed_size 37908
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 352
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 56
		.amdhsa_next_free_sgpr 62
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 51
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end7:
	.size	_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii, .Lfunc_end7-_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
                                        ; -- End function
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.num_vgpr, 56
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.num_agpr, 0
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.numbered_sgpr, 62
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.private_seg_size, 0
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.uses_vcc, 1
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.uses_flat_scratch, 0
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.has_dyn_sized_stack, 0
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.has_recursion, 0
	.set _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 6428
; TotalNumSgprs: 64
; NumVgprs: 56
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 37908 bytes/workgroup (compile time only)
; SGPRBlocks: 7
; VGPRBlocks: 6
; NumSGPRsForWavesPerEU: 64
; NumVGPRsForWavesPerEU: 56
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z16blapo_update_inePKxPKiiPKfPviiPfi ; -- Begin function _Z16blapo_update_inePKxPKiiPKfPviiPfi
	.globl	_Z16blapo_update_inePKxPKiiPKfPviiPfi
	.p2align	8
	.type	_Z16blapo_update_inePKxPKiiPKfPviiPfi,@function
_Z16blapo_update_inePKxPKiiPKfPviiPfi:  ; @_Z16blapo_update_inePKxPKiiPKfPviiPfi
; %bb.0:
	s_load_b64 s[12:13], s[0:1], 0x28
	v_cmp_eq_u32_e64 s2, 0, v0
	v_lshlrev_b32_e32 v20, 2, v0
	v_cmp_gt_u32_e64 s3, 0x80, v0
	v_cmp_gt_u32_e64 s4, 64, v0
	v_cmp_gt_u32_e64 s5, 32, v0
	v_cmp_gt_u32_e64 s6, 16, v0
	v_cmp_gt_u32_e64 s7, 8, v0
	v_cmp_gt_u32_e64 s8, 4, v0
	v_cmp_gt_u32_e64 s9, 2, v0
	s_mov_b32 s25, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s13
	s_cbranch_scc1 .LBB8_101
; %bb.1:
	s_clause 0x3
	s_load_b32 s31, s[0:1], 0x10
	s_load_b128 s[16:19], s[0:1], 0x0
	s_load_b128 s[20:23], s[0:1], 0x18
	s_load_b32 s14, s[0:1], 0x40
	v_dual_mov_b32 v9, 0 :: v_dual_add_nc_u32 v22, 0x800, v20
	s_mov_b32 s26, s15
	s_delay_alu instid0(VALU_DEP_1)
	v_dual_mov_b32 v10, v9 :: v_dual_add_nc_u32 v21, 0x400, v20
	v_mov_b32_e32 v11, v9
	v_mov_b32_e32 v12, v9
	v_mov_b32_e32 v13, v9
	v_mov_b32_e32 v14, v9
	v_mov_b32_e32 v15, v9
	v_mov_b32_e32 v16, v9
	v_dual_mov_b32 v1, v9 :: v_dual_mov_b32 v2, v10
	v_dual_mov_b32 v3, v11 :: v_dual_mov_b32 v4, v12
	v_dual_mov_b32 v5, v13 :: v_dual_mov_b32 v6, v14
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s31, 1
	v_dual_mov_b32 v7, v15 :: v_dual_mov_b32 v8, v16
	s_cselect_b32 s30, -1, 0
	s_add_i32 s31, s31, -1
	s_cmp_lg_u32 s12, 0
	s_cselect_b32 s33, -1, 0
	s_add_u32 s34, s18, 16
	s_addc_u32 s35, s19, 0
	s_branch .LBB8_5
.LBB8_2:                                ;   in Loop: Header=BB8_5 Depth=1
	s_ashr_i32 s27, s26, 31
	v_mov_b32_e32 v10, s10
	s_lshl_b64 s[28:29], s[26:27], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s28, s22, s28
	s_addc_u32 s29, s23, s29
	global_store_d16_hi_b16 v9, v10, s[28:29]
.LBB8_3:                                ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB8_4:                                ;   in Loop: Header=BB8_5 Depth=1
	s_add_i32 s26, s26, s14
	s_waitcnt_vscnt null, 0x0
	s_cmp_ge_i32 s26, s13
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB8_102
.LBB8_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB8_7 Depth 2
                                        ;     Child Loop BB8_16 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s30
	s_mov_b32 s24, s25
	s_cbranch_vccnz .LBB8_9
; %bb.6:                                ;   in Loop: Header=BB8_5 Depth=1
	s_mov_b32 s10, 0
	s_mov_b32 s11, s31
.LBB8_7:                                ;   Parent Loop BB8_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s12, s10, s11
	s_add_i32 s12, s12, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s12, s12, 1
	s_mul_i32 s24, s12, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[28:29], s[24:25], 2
	s_add_u32 s28, s34, s28
	s_addc_u32 s29, s35, s29
	s_add_i32 s27, s12, -1
	global_load_b32 v10, v9, s[28:29]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s24, v10
	s_cmp_gt_i32 s24, s26
	s_cselect_b32 s11, s27, s11
	s_cselect_b32 s10, s10, s12
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s10, s11
	s_cbranch_scc1 .LBB8_7
; %bb.8:                                ;   in Loop: Header=BB8_5 Depth=1
	s_mul_i32 s24, s10, 6
.LBB8_9:                                ;   in Loop: Header=BB8_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[24:25], 2
	s_add_u32 s10, s18, s10
	s_addc_u32 s11, s19, s11
	s_clause 0x1
	global_load_b64 v[18:19], v9, s[10:11] offset:16
	global_load_b96 v[14:16], v9, s[10:11]
	s_lshl_b64 s[10:11], s[24:25], 3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s28, s16, s10
	s_addc_u32 s29, s17, s11
	s_waitcnt vmcnt(1)
	v_readfirstlane_b32 s37, v19
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s24, v14
	v_readfirstlane_b32 s38, v15
	v_readfirstlane_b32 s36, v16
	s_mul_i32 s10, s37, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s11, s10, 31
	s_lshl_b64 s[10:11], s[10:11], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s10, s20, s10
	s_addc_u32 s11, s21, s11
	s_clause 0x2
	global_load_b128 v[10:13], v9, s[28:29]
	global_load_b32 v19, v9, s[10:11]
	global_load_b32 v23, v9, s[10:11] offset:72
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB8_11
; %bb.10:                               ;   in Loop: Header=BB8_5 Depth=1
	s_clause 0x1
	global_load_b128 v[14:17], v9, s[28:29] offset:32
	global_load_b32 v24, v9, s[10:11] offset:24
	s_lshl_b32 s28, s26, 1
	s_ashr_i32 s27, s26, 31
	s_ashr_i32 s29, s28, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	s_lshl_b64 s[10:11], s[28:29], 2
	s_waitcnt vmcnt(1)
	v_add_co_u32 v16, vcc_lo, v16, s10
	v_add_co_ci_u32_e64 v17, null, s11, v17, vcc_lo
	s_lshl_b64 s[10:11], s[26:27], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	v_add_co_u32 v14, vcc_lo, v14, s10
	flat_load_b32 v25, v[16:17]
	v_add_co_ci_u32_e64 v15, null, s11, v15, vcc_lo
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v9, v25 offset:3076
	flat_load_b32 v16, v[16:17] offset:4
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v9, v16 offset:3084
	flat_load_b32 v14, v[14:15]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b32 v9, v14 offset:3072
	ds_store_b32 v9, v24 offset:3080
.LBB8_11:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b128 v[14:17], v9 offset:3072
	v_sub_nc_u32_e32 v18, s26, v18
	v_dual_mov_b32 v26, 0 :: v_dual_mov_b32 v25, 0
	s_mov_b32 s27, exec_lo
	s_delay_alu instid0(VALU_DEP_2)
	v_mul_lo_u32 v24, s36, v18
	s_waitcnt lgkmcnt(0)
	v_cmp_le_f32_e64 s10, 0, v15
	v_cmpx_gt_i32_e64 s36, v0
	s_cbranch_execz .LBB8_63
; %bb.12:                               ;   in Loop: Header=BB8_5 Depth=1
	v_dual_max_f32 v29, v14, v14 :: v_dual_add_nc_u32 v18, v0, v24
	v_mul_f32_e64 v27, v15, -v19
	v_max_f32_e64 v28, -v14, -v14
	v_dual_mov_b32 v26, 0 :: v_dual_mov_b32 v25, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_ashrrev_i32_e32 v19, 31, v18
	v_mov_b32_e32 v30, v0
	s_cmp_lt_u32 s37, 8
	s_mov_b32 s28, 0
	s_cselect_b32 s11, -1, 0
	v_lshlrev_b64 v[14:15], 1, v[18:19]
	v_lshlrev_b64 v[18:19], 2, v[18:19]
	s_branch .LBB8_16
.LBB8_13:                               ;   in Loop: Header=BB8_16 Depth=2
	s_or_b32 exec_lo, exec_lo, s29
	s_delay_alu instid0(VALU_DEP_1)
	v_and_b32_e32 v33, 0xffff0000, v33
.LBB8_14:                               ;   in Loop: Header=BB8_16 Depth=2
	s_mov_b32 m0, s37
	v_dual_mov_b32 v41, v8 :: v_dual_mov_b32 v40, v7
	v_movrels_b32_e32 v42, v1
	v_dual_mov_b32 v35, v2 :: v_dual_mov_b32 v34, v1
	v_dual_sub_f32 v32, v32, v31 :: v_dual_mov_b32 v39, v6
	v_mov_b32_e32 v38, v5
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_dual_fmac_f32 v42, v33, v33 :: v_dual_fmac_f32 v25, v31, v31
	v_dual_mov_b32 v37, v4 :: v_dual_mov_b32 v36, v3
	v_fmac_f32_e32 v26, v32, v32
	s_delay_alu instid0(VALU_DEP_3)
	v_movreld_b32_e32 v34, v42
	v_cndmask_b32_e64 v8, v8, v41, s11
	v_cndmask_b32_e64 v7, v7, v40, s11
	v_cndmask_b32_e64 v6, v6, v39, s11
	v_cndmask_b32_e64 v5, v5, v38, s11
	v_cndmask_b32_e64 v4, v4, v37, s11
	v_cndmask_b32_e64 v3, v3, v36, s11
	v_cndmask_b32_e64 v2, v2, v35, s11
	v_cndmask_b32_e64 v1, v1, v34, s11
.LBB8_15:                               ;   in Loop: Header=BB8_16 Depth=2
	s_or_b32 exec_lo, exec_lo, s12
	v_add_nc_u32_e32 v30, 0x100, v30
	v_add_co_u32 v14, vcc_lo, 0x200, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v15, null, 0, v15, vcc_lo
	v_cmp_le_i32_e32 vcc_lo, s36, v30
	v_add_co_u32 v18, s12, 0x400, v18
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v19, null, 0, v19, s12
	s_or_b32 s28, vcc_lo, s28
	s_and_not1_b32 exec_lo, exec_lo, s28
	s_cbranch_execz .LBB8_62
.LBB8_16:                               ;   Parent Loop BB8_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v31, v24, v30
	s_mov_b32 s12, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s24, v31
	s_cbranch_execz .LBB8_15
; %bb.17:                               ;   in Loop: Header=BB8_16 Depth=2
	s_mov_b32 s40, -1
	s_mov_b32 s29, 0
	s_cmp_lt_i32 s38, 1
	s_mov_b32 s39, 0
                                        ; implicit-def: $vgpr33
	s_cbranch_scc0 .LBB8_27
; %bb.18:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB8_30
.LBB8_19:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB8_31
.LBB8_20:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB8_22
.LBB8_21:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v19, vcc_lo
	flat_load_b32 v33, v[31:32]
.LBB8_22:                               ;   in Loop: Header=BB8_16 Depth=2
	s_mov_b32 s40, -1
	s_mov_b32 s29, 0
	s_cmp_lt_i32 s38, 1
	s_mov_b32 s39, 0
                                        ; implicit-def: $vgpr31
	s_cbranch_scc0 .LBB8_32
; %bb.23:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB8_35
.LBB8_24:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB8_36
.LBB8_25:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccz .LBB8_37
.LBB8_26:                               ;   in Loop: Header=BB8_16 Depth=2
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v32, v31
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccz .LBB8_38
	s_branch .LBB8_43
.LBB8_27:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
                                        ; implicit-def: $vgpr33
	s_cbranch_scc0 .LBB8_29
; %bb.28:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v33, 16, v31
.LBB8_29:                               ;   in Loop: Header=BB8_16 Depth=2
	s_branch .LBB8_19
.LBB8_30:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB8_20
.LBB8_31:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v15, vcc_lo
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v33, v31
	s_cbranch_execz .LBB8_21
	s_branch .LBB8_22
.LBB8_32:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
                                        ; implicit-def: $vgpr31
	s_cbranch_scc0 .LBB8_34
; %bb.33:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v31, 16, v31
.LBB8_34:                               ;   in Loop: Header=BB8_16 Depth=2
	s_branch .LBB8_24
.LBB8_35:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB8_25
.LBB8_36:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v15, vcc_lo
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v31, v31
	s_cbranch_execnz .LBB8_26
.LBB8_37:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v19, vcc_lo
	flat_load_b32 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v32, v31
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccnz .LBB8_43
.LBB8_38:                               ;   in Loop: Header=BB8_16 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_max_f32_e32 v32, v33, v33
	s_mov_b32 s40, -1
	s_mov_b32 s29, 0
	s_cmp_lt_i32 s38, 1
	s_mov_b32 s39, 0
	v_maxmin_f32 v33, v32, v28, v29
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v32, v16, v31 :: v_dual_mul_f32 v33, v17, v33
	v_fmac_f32_e32 v32, v27, v33
	s_cbranch_scc0 .LBB8_53
; %bb.39:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB8_60
.LBB8_40:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB8_61
.LBB8_41:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB8_43
.LBB8_42:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v33, vcc_lo, v10, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v34, null, v11, v19, vcc_lo
	flat_store_b32 v[33:34], v32
.LBB8_43:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_lt_i32 s38, 2
	s_mov_b32 s29, -1
                                        ; implicit-def: $vgpr33
	s_cbranch_scc1 .LBB8_47
; %bb.44:                               ;   in Loop: Header=BB8_16 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v33, v32
	s_cmp_eq_u32 s38, 2
	s_cbranch_scc0 .LBB8_46
; %bb.45:                               ;   in Loop: Header=BB8_16 Depth=2
	v_cvt_f16_f32_e32 v33, v32
	s_delay_alu instid0(VALU_DEP_1)
	v_cvt_f32_f16_e32 v33, v33
.LBB8_46:                               ;   in Loop: Header=BB8_16 Depth=2
	s_mov_b32 s29, 0
.LBB8_47:                               ;   in Loop: Header=BB8_16 Depth=2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB8_14
; %bb.48:                               ;   in Loop: Header=BB8_16 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v33, v32
	s_cmp_lg_u32 s38, 1
	s_cbranch_scc1 .LBB8_14
; %bb.49:                               ;   in Loop: Header=BB8_16 Depth=2
	v_and_b32_e32 v33, 0x7f800000, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v33
                                        ; implicit-def: $vgpr33
	s_and_saveexec_b32 s29, vcc_lo
	s_xor_b32 s29, exec_lo, s29
; %bb.50:                               ;   in Loop: Header=BB8_16 Depth=2
	v_bfe_u32 v33, v32, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v33, v32, v33, 0x7fff
; %bb.51:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_saveexec_b32 s29, s29
	s_cbranch_execz .LBB8_13
; %bb.52:                               ;   in Loop: Header=BB8_16 Depth=2
	v_and_b32_e32 v33, 0xffff, v32
	v_or_b32_e32 v34, 0x10000, v32
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v33
	v_cndmask_b32_e32 v33, v34, v32, vcc_lo
	s_branch .LBB8_13
.LBB8_53:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
	s_cbranch_scc0 .LBB8_59
; %bb.54:                               ;   in Loop: Header=BB8_16 Depth=2
	v_and_b32_e32 v33, 0x7f800000, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v33
                                        ; implicit-def: $vgpr33
	s_and_saveexec_b32 s39, vcc_lo
	s_xor_b32 s39, exec_lo, s39
; %bb.55:                               ;   in Loop: Header=BB8_16 Depth=2
	v_bfe_u32 v33, v32, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v33, v32, v33, 0x7fff
; %bb.56:                               ;   in Loop: Header=BB8_16 Depth=2
	s_and_not1_saveexec_b32 s39, s39
; %bb.57:                               ;   in Loop: Header=BB8_16 Depth=2
	v_and_b32_e32 v33, 0xffff, v32
	v_or_b32_e32 v34, 0x10000, v32
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v33
	v_cndmask_b32_e32 v33, v34, v32, vcc_lo
; %bb.58:                               ;   in Loop: Header=BB8_16 Depth=2
	s_or_b32 exec_lo, exec_lo, s39
	v_add_co_u32 v34, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v35, null, v11, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_store_d16_hi_b16 v[34:35], v33
.LBB8_59:                               ;   in Loop: Header=BB8_16 Depth=2
	s_branch .LBB8_40
.LBB8_60:                               ;   in Loop: Header=BB8_16 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB8_41
.LBB8_61:                               ;   in Loop: Header=BB8_16 Depth=2
	v_add_co_u32 v33, vcc_lo, v10, v14
	v_cvt_f16_f32_e32 v35, v32
	v_add_co_ci_u32_e64 v34, null, v11, v15, vcc_lo
	flat_store_b16 v[33:34], v35
	s_cbranch_execz .LBB8_42
	s_branch .LBB8_43
.LBB8_62:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s28
.LBB8_63:                               ;   in Loop: Header=BB8_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s27
	s_and_b32 s10, s33, s10
	s_and_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccz .LBB8_4
; %bb.64:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_store_b32 v21, v26
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s3
	s_cbranch_execz .LBB8_66
; %bb.65:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[10:11], v21 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_66:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB8_68
; %bb.67:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[10:11], v21 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_68:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB8_70
; %bb.69:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_70:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB8_72
; %bb.71:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_72:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB8_74
; %bb.73:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_74:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s8
	s_cbranch_execz .LBB8_76
; %bb.75:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_76:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB8_78
; %bb.77:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB8_78:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB8_80
; %bb.79:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_b32 v10, v9 offset:1028
	ds_load_b32 v11, v21
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v11
	ds_store_b32 v21, v10
.LBB8_80:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v10, v9 offset:1024
	ds_store_b32 v22, v25
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s3
	s_cbranch_execz .LBB8_82
; %bb.81:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[11:12], v22 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_82:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB8_84
; %bb.83:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[11:12], v22 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_84:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB8_86
; %bb.85:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_86:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB8_88
; %bb.87:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_88:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB8_90
; %bb.89:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_90:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s8
	s_cbranch_execz .LBB8_92
; %bb.91:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_92:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB8_94
; %bb.93:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB8_94:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB8_96
; %bb.95:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_b32 v11, v9 offset:2052
	ds_load_b32 v12, v22
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v12
	ds_store_b32 v22, v11
.LBB8_96:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB8_3
; %bb.97:                               ;   in Loop: Header=BB8_5 Depth=1
	v_sub_nc_u32_e32 v11, s24, v24
	s_mov_b32 s24, -1
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_min_i32_e32 v11, s36, v11
	v_cvt_f32_i32_e32 v11, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v11, 1.0, v11
	v_div_scale_f32 v12, null, v11, v11, 1.0
	v_div_scale_f32 v15, vcc_lo, 1.0, v11, 1.0
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v13, v12
	s_waitcnt_depctr 0xfff
	v_fma_f32 v14, -v12, v13, 1.0
	v_fmac_f32_e32 v13, v14, v13
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v14, v15, v13
	v_fma_f32 v16, -v12, v14, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v14, v16, v13
	ds_load_b32 v16, v9 offset:2048
	v_fma_f32 v12, -v12, v14, v15
	v_div_fmas_f32 v12, v12, v13, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_fixup_f32 v11, v12, v11, 1.0
	v_max_f32_e32 v12, v23, v23
	v_mul_f32_e32 v10, v11, v10
	s_waitcnt lgkmcnt(0)
	v_fma_f32 v11, v11, v16, v23
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v10, 0, v10 :: v_dual_max_f32 v11, v11, v12
	v_div_scale_f32 v12, null, v11, v11, v10
	v_div_scale_f32 v15, vcc_lo, v10, v11, v10
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v13, v12
	s_waitcnt_depctr 0xfff
	v_fma_f32 v14, -v12, v13, 1.0
	v_fmac_f32_e32 v13, v14, v13
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v14, v15, v13
	v_fma_f32 v16, -v12, v14, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v14, v16, v13
	v_fma_f32 v12, -v12, v14, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v12, v12, v13, v14
	v_div_fixup_f32 v10, v12, v11, v10
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v11, 0x4f800000, v10
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v10
	v_cndmask_b32_e32 v10, v10, v11, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_3) | instid1(VALU_DEP_2)
	v_sqrt_f32_e32 v11, v10
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v12, -1, v11
	v_add_nc_u32_e32 v13, 1, v11
	v_fma_f32 v14, -v12, v11, v10
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v15, -v13, v11, v10
	v_cmp_ge_f32_e64 s10, 0, v14
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cndmask_b32_e64 v11, v11, v12, s10
	v_cmp_lt_f32_e64 s10, 0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v11, v11, v13, s10
                                        ; implicit-def: $sgpr10
	v_mul_f32_e32 v12, 0x37800000, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e32 v11, v11, v12, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v10, 0x260
	v_cndmask_b32_e32 v10, v11, v10, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_and_b32_e32 v11, 0x7f800000, v10
	v_readfirstlane_b32 s12, v10
	v_cmp_eq_u32_e32 vcc_lo, 0x7f800000, v11
	s_cbranch_vccnz .LBB8_99
; %bb.98:                               ;   in Loop: Header=BB8_5 Depth=1
	s_bfe_u32 s10, s12, 0x10010
	s_mov_b32 s24, 0
	s_add_i32 s10, s12, s10
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s10, 0x7fff
.LBB8_99:                               ;   in Loop: Header=BB8_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s24
	s_cbranch_vccnz .LBB8_2
; %bb.100:                              ;   in Loop: Header=BB8_5 Depth=1
	s_and_b32 s10, s12, 0xffff
	s_or_b32 s24, s12, 0x10000
	s_cmp_eq_u32 s10, 0
	s_cselect_b32 s10, s12, s24
	s_branch .LBB8_2
.LBB8_101:
	v_mov_b32_e32 v1, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v2, v1
	v_mov_b32_e32 v3, v1
	v_mov_b32_e32 v4, v1
	v_mov_b32_e32 v5, v1
	v_mov_b32_e32 v6, v1
	v_mov_b32_e32 v7, v1
	v_mov_b32_e32 v8, v1
.LBB8_102:
	s_clause 0x1
	s_load_b64 s[8:9], s[0:1], 0x30
	s_load_b32 s12, s[0:1], 0x38
	v_cmp_gt_u32_e32 vcc_lo, 0x80, v0
	v_cmp_gt_u32_e64 s0, 64, v0
	v_cmp_gt_u32_e64 s1, 32, v0
	v_cmp_gt_u32_e64 s2, 16, v0
	v_cmp_gt_u32_e64 s3, 8, v0
	v_cmp_gt_u32_e64 s4, 4, v0
	v_cmp_gt_u32_e64 s5, 2, v0
	v_cmp_eq_u32_e64 s6, 0, v0
	v_mov_b32_e32 v0, 0
	s_mov_b32 s13, 0
	s_branch .LBB8_104
.LBB8_103:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s14
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s13, 8
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB8_124
.LBB8_104:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB8_123 Depth 2
	s_mov_b32 m0, s13
	v_movrels_b32_e32 v9, v1
	ds_store_b32 v20, v9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB8_106
; %bb.105:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_stride64_b32 v[9:10], v20 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_106:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB8_108
; %bb.107:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_stride64_b32 v[9:10], v20 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_108:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB8_110
; %bb.109:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_110:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB8_112
; %bb.111:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_112:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB8_114
; %bb.113:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_114:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB8_116
; %bb.115:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_116:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB8_118
; %bb.117:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB8_118:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB8_120
; %bb.119:                              ;   in Loop: Header=BB8_104 Depth=1
	ds_load_b32 v9, v0 offset:4
	ds_load_b32 v10, v20
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v9, v10
	ds_store_b32 v20, v9
.LBB8_120:                              ;   in Loop: Header=BB8_104 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v9, v0
	s_waitcnt lgkmcnt(0)
	v_cmp_neq_f32_e64 s7, 0, v9
	s_and_b32 s7, s6, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s14, s7
	s_cbranch_execz .LBB8_103
; %bb.121:                              ;   in Loop: Header=BB8_104 Depth=1
	s_mov_b32 s16, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v10, s16, 0
	v_cmp_eq_u32_e64 s7, 0, v10
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB8_103
; %bb.122:                              ;   in Loop: Header=BB8_104 Depth=1
	s_mul_i32 s7, s13, s12
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s10, s7, s15
	s_ashr_i32 s11, s10, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[10:11], 2
	s_add_u32 s10, s8, s10
	s_addc_u32 s11, s9, s11
	s_bcnt1_i32_b32 s7, s16
	global_load_b32 v10, v0, s[10:11]
	v_cvt_f32_ubyte0_e32 v11, s7
	s_mov_b32 s16, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v11, v9, v11
.LBB8_123:                              ;   Parent Loop BB8_104 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v9, v10, v11
	global_atomic_cmpswap_b32 v9, v0, v[9:10], s[10:11] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v9, v10
	v_mov_b32_e32 v10, v9
	s_or_b32 s16, s7, s16
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s16
	s_cbranch_execnz .LBB8_123
	s_branch .LBB8_103
.LBB8_124:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z16blapo_update_inePKxPKiiPKfPviiPfi
		.amdhsa_group_segment_fixed_size 3088
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 320
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 43
		.amdhsa_next_free_sgpr 41
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 34
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end8:
	.size	_Z16blapo_update_inePKxPKiiPKfPviiPfi, .Lfunc_end8-_Z16blapo_update_inePKxPKiiPKfPviiPfi
                                        ; -- End function
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.num_vgpr, 43
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.num_agpr, 0
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.numbered_sgpr, 41
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.private_seg_size, 0
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.uses_vcc, 1
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.uses_flat_scratch, 0
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.has_dyn_sized_stack, 0
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.has_recursion, 0
	.set _Z16blapo_update_inePKxPKiiPKfPviiPfi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 4244
; TotalNumSgprs: 43
; NumVgprs: 43
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 3088 bytes/workgroup (compile time only)
; SGPRBlocks: 5
; VGPRBlocks: 5
; NumSGPRsForWavesPerEU: 43
; NumVGPRsForWavesPerEU: 43
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i ; -- Begin function _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
	.globl	_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
	.p2align	8
	.type	_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i,@function
_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i: ; @_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
; %bb.0:
	s_load_b64 s[34:35], s[0:1], 0x58
	v_cmp_eq_u32_e64 s2, 0, v0
	v_cmp_gt_u32_e64 s3, 0x80, v0
	v_cmp_gt_u32_e64 s4, 64, v0
	v_cmp_gt_u32_e64 s5, 32, v0
	v_cmp_gt_u32_e64 s6, 16, v0
	v_cmp_gt_u32_e64 s7, 8, v0
	v_cmp_gt_u32_e64 s8, 4, v0
	v_cmp_gt_u32_e64 s9, 2, v0
	s_mov_b32 s41, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s35
	s_cbranch_scc1 .LBB9_152
; %bb.1:
	s_clause 0x3
	s_load_b32 s52, s[0:1], 0x10
	s_load_b128 s[36:39], s[0:1], 0x0
	s_load_b512 s[16:31], s[0:1], 0x18
	s_load_b32 s14, s[0:1], 0x70
	v_dual_mov_b32 v34, 0 :: v_dual_lshlrev_b32 v41, 2, v0
	v_add_nc_u32_e64 v42, 0x9400, 0
	v_mov_b32_e32 v33, -1.0
	s_mov_b32 s42, s15
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_or_b32_e32 v43, 0x8000, v41
	v_dual_mov_b32 v1, v34 :: v_dual_add_nc_u32 v44, 0x8400, v41
	v_mov_b32_e32 v2, v34
	v_dual_mov_b32 v3, v34 :: v_dual_add_nc_u32 v46, 0x800, v43
	v_dual_mov_b32 v4, v34 :: v_dual_add_nc_u32 v47, 0xc00, v43
	v_dual_mov_b32 v5, v34 :: v_dual_add_nc_u32 v48, 0x1000, v43
	v_mov_b32_e32 v6, v34
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s52, 1
	v_mov_b32_e32 v7, v34
	s_cselect_b32 s33, -1, 0
	s_add_i32 s52, s52, -1
	s_cmp_eq_u32 s34, 0
	v_dual_mov_b32 v8, v34 :: v_dual_add_nc_u32 v45, 0x400, v43
	s_cselect_b32 s10, -1, 0
	s_cmp_lg_u32 s34, 0
	s_cselect_b32 s34, -1, 0
	s_add_u32 s53, s38, 16
	s_addc_u32 s54, s39, 0
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s40, s41
	s_cbranch_vccnz .LBB9_5
.LBB9_2:
	s_mov_b32 s11, 0
	s_mov_b32 s12, s52
.LBB9_3:                                ; =>This Inner Loop Header: Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s13, s11, s12
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s13, s13, 1
	s_mul_i32 s40, s13, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[44:45], s[40:41], 2
	s_add_u32 s44, s53, s44
	s_addc_u32 s45, s54, s45
	s_add_i32 s43, s13, -1
	global_load_b32 v9, v34, s[44:45]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s40, v9
	s_cmp_gt_i32 s40, s42
	s_cselect_b32 s12, s43, s12
	s_cselect_b32 s11, s11, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s11, s12
	s_cbranch_scc1 .LBB9_3
; %bb.4:
	s_mul_i32 s40, s11, 6
.LBB9_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB9_18 Depth 2
                                        ;     Child Loop BB9_83 Depth 2
                                        ;     Child Loop BB9_114 Depth 2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[12:13], s[40:41], 2
	s_add_u32 s12, s38, s12
	s_addc_u32 s13, s39, s13
	global_load_b96 v[27:29], v34, s[12:13]
	s_waitcnt vmcnt(0)
	v_cmp_lt_i32_e32 vcc_lo, 0x1000, v29
	v_readfirstlane_b32 s55, v27
	v_readfirstlane_b32 s56, v28
	s_cbranch_vccnz .LBB9_39
; %bb.6:                                ;   in Loop: Header=BB9_5 Depth=1
	global_load_b64 v[39:40], v34, s[12:13] offset:16
	s_lshl_b64 s[12:13], s[40:41], 3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s50, s36, s12
	s_addc_u32 s51, s37, s13
	s_clause 0x2
	global_load_b128 v[17:20], v34, s[50:51]
	global_load_b64 v[35:36], v34, s[50:51] offset:32
	global_load_b128 v[25:28], v34, s[50:51] offset:16
	s_waitcnt vmcnt(3)
	v_readfirstlane_b32 s46, v40
	s_mul_i32 s12, s46, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s13, s12, 31
	s_lshl_b64 s[12:13], s[12:13], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s44, s16, s12
	s_addc_u32 s45, s17, s13
	s_ashr_i32 s47, s46, 31
	s_clause 0x1
	global_load_b64 v[37:38], v34, s[44:45] offset:16
	global_load_b128 v[21:24], v34, s[44:45]
	s_lshl_b64 s[48:49], s[46:47], 2
	s_clause 0x1
	global_load_b128 v[13:16], v34, s[44:45] offset:44
	global_load_b128 v[9:12], v34, s[44:45] offset:28
	s_add_u32 s12, s18, s48
	s_addc_u32 s13, s19, s49
	s_clause 0x1
	global_load_b96 v[30:32], v34, s[44:45] offset:60
	global_load_b32 v40, v34, s[12:13]
	s_and_saveexec_b32 s13, s2
	s_cbranch_execz .LBB9_14
; %bb.7:                                ;   in Loop: Header=BB9_5 Depth=1
	s_ashr_i32 s43, s42, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[58:59], s[42:43], 2
	s_lshl_b64 s[60:61], s[42:43], 1
	s_add_u32 s62, s20, s48
	s_addc_u32 s63, s21, s49
	s_add_u32 s64, s22, s48
	s_addc_u32 s65, s23, s49
	s_waitcnt vmcnt(6)
	v_add_co_u32 v49, vcc_lo, v25, s58
	s_add_u32 s66, s28, s48
	s_addc_u32 s67, s29, s49
	v_add_co_ci_u32_e64 v50, null, s59, v26, vcc_lo
	v_add_co_u32 v54, vcc_lo, v27, s60
	global_load_b32 v58, v34, s[66:67]
	v_add_co_ci_u32_e64 v55, null, s61, v28, vcc_lo
	v_add_co_u32 v56, vcc_lo, v35, s58
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v57, null, s59, v36, vcc_lo
	s_clause 0x1
	global_load_b32 v53, v34, s[62:63]
	global_load_b32 v52, v34, s[64:65]
	flat_load_b32 v50, v[49:50]
	flat_load_u16 v51, v[54:55]
	flat_load_b32 v49, v[56:57]
	s_waitcnt vmcnt(5)
	v_cmp_ne_u32_e32 vcc_lo, s42, v58
	s_cbranch_vccnz .LBB9_9
; %bb.8:                                ;   in Loop: Header=BB9_5 Depth=1
	v_dual_sub_f32 v54, 1.0, v22 :: v_dual_sub_f32 v55, 1.0, v23
	s_add_u32 s58, s26, s48
	s_addc_u32 s59, s27, s49
	s_add_u32 s60, s24, s48
	s_waitcnt vmcnt(3)
	v_dual_fmac_f32 v54, v22, v53 :: v_dual_fmac_f32 v55, v23, v52
	s_addc_u32 s61, s25, s49
	s_clause 0x1
	global_store_b32 v34, v54, s[60:61]
	global_store_b32 v34, v55, s[58:59]
.LBB9_9:                                ;   in Loop: Header=BB9_5 Depth=1
	s_waitcnt vmcnt(4)
	v_dual_max_f32 v53, v53, v53 :: v_dual_max_f32 v54, v38, v38
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_dual_max_f32 v52, v52, v52 :: v_dual_max_f32 v49, v49, v49
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_max_f32 v16, v16, v16 :: v_dual_max_f32 v53, v53, v54
	v_dual_max_f32 v52, v52, v54 :: v_dual_lshlrev_b32 v51, 16, v51
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_div_scale_f32 v54, null, v53, v53, v50
	v_div_scale_f32 v55, null, v52, v52, v51
	v_div_scale_f32 v60, vcc_lo, v50, v53, v50
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_rcp_f32_e32 v56, v54
	v_rcp_f32_e32 v57, v55
	s_waitcnt_depctr 0xfff
	v_fma_f32 v58, -v54, v56, 1.0
	v_fma_f32 v59, -v55, v57, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_dual_fmac_f32 v56, v58, v56 :: v_dual_fmac_f32 v57, v59, v57
	v_div_scale_f32 v58, s11, v51, v52, v51
	v_mul_f32_e32 v59, v60, v56
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v62, -v54, v59, v60
	v_fmac_f32_e32 v59, v62, v56
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v54, -v54, v59, v60
	v_div_fmas_f32 v54, v54, v56, v59
	s_mov_b32 vcc_lo, s11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v50, v54, v53, v50
	v_dual_mul_f32 v61, v58, v57 :: v_dual_add_f32 v50, v24, v50
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v63, -v55, v61, v58
	v_dual_max_f32 v50, 0, v50 :: v_dual_fmac_f32 v61, v63, v57
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v55, -v55, v61, v58
	v_div_fmas_f32 v55, v55, v57, v61
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v50
	v_div_fixup_f32 v51, v55, v52, v51
	v_mul_f32_e32 v52, 0x4f800000, v50
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v50, v50, v52, vcc_lo
	v_sqrt_f32_e32 v52, v50
	s_waitcnt_depctr 0xfff
	v_dual_add_f32 v51, v24, v51 :: v_dual_add_nc_u32 v54, -1, v52
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_max_f32 v51, 0, v51 :: v_dual_add_nc_u32 v56, 1, v52
	v_fma_f32 v58, -v54, v52, v50
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_mul_f32_e32 v53, 0x4f800000, v51
	v_cmp_gt_f32_e64 s11, 0xf800000, v51
	v_fma_f32 v60, -v56, v52, v50
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cmp_ge_f32_e64 s12, 0, v58
	v_cndmask_b32_e64 v51, v51, v53, s11
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v52, v52, v54, s12
	v_sqrt_f32_e32 v53, v51
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v55, -1, v53
	v_add_nc_u32_e32 v57, 1, v53
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v59, -v55, v53, v51
	v_fma_f32 v61, -v57, v53, v51
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s12, 0, v59
	v_cndmask_b32_e64 v53, v53, v55, s12
	v_cmp_lt_f32_e64 s12, 0, v60
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v52, v52, v56, s12
	v_cmp_lt_f32_e64 s12, 0, v61
	v_mul_f32_e32 v54, 0x37800000, v52
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_cndmask_b32_e32 v52, v52, v54, vcc_lo
	v_mul_f32_e32 v54, v12, v40
	v_cndmask_b32_e64 v53, v53, v57, s12
	v_cmp_class_f32_e64 vcc_lo, v50, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_mul_f32 v55, 0x37800000, v53 :: v_dual_cndmask_b32 v50, v52, v50
	v_cmp_class_f32_e64 vcc_lo, v51, 0x260
	v_max_f32_e32 v11, v11, v11
	v_cndmask_b32_e64 v53, v53, v55, s11
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v30, v30, v50
	v_dual_max_f32 v52, v11, v54 :: v_dual_cndmask_b32 v51, v53, v51
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v31, v31, v51
	v_max3_f32 v31, v30, v31, v52
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v30, v49, v11 :: v_dual_min_f32 v31, v31, v16
	v_cmp_ngt_f32_e32 vcc_lo, v31, v30
	v_max_f32_e32 v49, v31, v31
                                        ; implicit-def: $vgpr31
	s_and_saveexec_b32 s11, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_xor_b32 s11, exec_lo, s11
; %bb.10:                               ;   in Loop: Header=BB9_5 Depth=1
	v_sub_f32_e32 v31, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v30, v31, v30
	v_max_f32_e32 v31, v49, v30
                                        ; implicit-def: $vgpr30
                                        ; implicit-def: $vgpr49
; %bb.11:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_saveexec_b32 s11, s11
; %bb.12:                               ;   in Loop: Header=BB9_5 Depth=1
	v_add_f32_e32 v15, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v15, v15, v30
	v_min_f32_e32 v31, v49, v15
; %bb.13:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v15, v31, v31
	v_maxmin_f32 v11, v15, v11, v16
	ds_store_2addr_b32 v42, v11, v32 offset1:4
.LBB9_14:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v49, v34 offset:37888
	v_sub_nc_u32_e32 v11, s42, v39
	v_cmp_lt_i32_e64 s11, v0, v29
	v_dual_mov_b32 v39, 0 :: v_dual_mov_b32 v52, 0
	v_mov_b32_e32 v50, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_mul_lo_u32 v32, v29, v11
	v_mov_b32_e32 v11, 0
	v_mov_b32_e32 v51, 0
	s_and_saveexec_b32 s13, s11
	s_cbranch_execz .LBB9_41
; %bb.15:                               ;   in Loop: Header=BB9_5 Depth=1
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_3) | instid1(VALU_DEP_3)
	v_dual_mov_b32 v11, 0 :: v_dual_add_nc_u32 v30, v0, v32
	s_waitcnt lgkmcnt(0)
	v_max_f32_e64 v53, -v49, -v49
	v_dual_max_f32 v54, v49, v49 :: v_dual_mov_b32 v39, 0
	v_ashrrev_i32_e32 v31, 31, v30
	v_dual_mov_b32 v55, v41 :: v_dual_mov_b32 v50, 0
	v_dual_mov_b32 v51, 0 :: v_dual_mov_b32 v52, 0
	s_delay_alu instid0(VALU_DEP_3)
	v_lshlrev_b64 v[15:16], 1, v[30:31]
	v_lshlrev_b64 v[30:31], 2, v[30:31]
	v_mov_b32_e32 v56, v0
	s_mov_b32 s40, 0
	s_branch .LBB9_18
.LBB9_16:                               ;   in Loop: Header=BB9_18 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_max_f32 v59, v57, v57 :: v_dual_and_b32 v60, 0x7fffffff, v58
	v_cmp_gt_f32_e64 s43, |v57|, v49
	v_dual_fmac_f32 v39, v57, v57 :: v_dual_fmac_f32 v50, v58, v58
	v_maxmin_f32 v59, v59, v53, v54
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v60
	v_cndmask_b32_e64 v61, 0, 1.0, s43
	v_cmp_class_f32_e64 s43, v57, 0x1f8
	v_add_f32_e32 v57, 1.0, v52
	ds_store_2addr_stride64_b32 v55, v59, v58 offset1:64
	v_add_f32_e32 v51, v51, v61
	s_and_b32 vcc_lo, s43, vcc_lo
	v_dual_fmac_f32 v11, v59, v59 :: v_dual_cndmask_b32 v52, v57, v52
.LBB9_17:                               ;   in Loop: Header=BB9_18 Depth=2
	s_or_b32 exec_lo, exec_lo, s12
	v_add_nc_u32_e32 v56, 0x100, v56
	v_add_co_u32 v15, vcc_lo, 0x200, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v16, null, 0, v16, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v56, v29
	v_add_co_u32 v30, s12, 0x400, v30
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v31, null, 0, v31, s12
	v_add_nc_u32_e32 v55, 0x400, v55
	s_or_b32 s40, vcc_lo, s40
	s_and_not1_b32 exec_lo, exec_lo, s40
	s_cbranch_execz .LBB9_40
.LBB9_18:                               ;   Parent Loop BB9_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v57, v32, v56
	s_mov_b32 s12, exec_lo
	v_cmpx_gt_i32_e64 s55, v57
	s_cbranch_execz .LBB9_17
; %bb.19:                               ;   in Loop: Header=BB9_18 Depth=2
	s_mov_b32 s57, -1
	s_mov_b32 s43, 0
	s_cmp_lt_i32 s56, 1
	s_mov_b32 s47, 0
                                        ; implicit-def: $vgpr57
	s_cbranch_scc0 .LBB9_28
; %bb.20:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_b32 vcc_lo, exec_lo, s57
	s_cbranch_vccnz .LBB9_31
.LBB9_21:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccz .LBB9_32
.LBB9_22:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB9_24
.LBB9_23:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v31, vcc_lo
	flat_load_b32 v57, v[57:58]
.LBB9_24:                               ;   in Loop: Header=BB9_18 Depth=2
	s_mov_b32 s57, -1
	s_mov_b32 s43, 0
	s_cmp_lt_i32 s56, 1
	s_mov_b32 s47, 0
                                        ; implicit-def: $vgpr58
	s_cbranch_scc0 .LBB9_33
; %bb.25:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_b32 vcc_lo, exec_lo, s57
	s_cbranch_vccnz .LBB9_36
.LBB9_26:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccz .LBB9_37
.LBB9_27:                               ;   in Loop: Header=BB9_18 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB9_16
	s_branch .LBB9_38
.LBB9_28:                               ;   in Loop: Header=BB9_18 Depth=2
	s_cmp_eq_u32 s56, 1
	s_mov_b32 s47, -1
                                        ; implicit-def: $vgpr57
	s_cbranch_scc0 .LBB9_30
; %bb.29:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v16, vcc_lo
	s_mov_b32 s47, 0
	flat_load_u16 v57, v[57:58]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v57, 16, v57
.LBB9_30:                               ;   in Loop: Header=BB9_18 Depth=2
	s_branch .LBB9_21
.LBB9_31:                               ;   in Loop: Header=BB9_18 Depth=2
	s_cmp_lg_u32 s56, 0
	s_mov_b32 s43, -1
	s_cselect_b32 s47, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccnz .LBB9_22
.LBB9_32:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v16, vcc_lo
	flat_load_u16 v57, v[57:58]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v57, v57
	s_cbranch_execz .LBB9_23
	s_branch .LBB9_24
.LBB9_33:                               ;   in Loop: Header=BB9_18 Depth=2
	s_cmp_eq_u32 s56, 1
	s_mov_b32 s47, -1
                                        ; implicit-def: $vgpr58
	s_cbranch_scc0 .LBB9_35
; %bb.34:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v16, vcc_lo
	s_mov_b32 s47, 0
	flat_load_u16 v58, v[58:59]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v58, 16, v58
.LBB9_35:                               ;   in Loop: Header=BB9_18 Depth=2
	s_branch .LBB9_26
.LBB9_36:                               ;   in Loop: Header=BB9_18 Depth=2
	s_cmp_lg_u32 s56, 0
	s_mov_b32 s43, -1
	s_cselect_b32 s47, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccnz .LBB9_27
.LBB9_37:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v16, vcc_lo
	flat_load_u16 v58, v[58:59]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v58, v58
	s_cbranch_execnz .LBB9_16
.LBB9_38:                               ;   in Loop: Header=BB9_18 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v31, vcc_lo
	flat_load_b32 v58, v[58:59]
	s_branch .LBB9_16
.LBB9_39:                               ;   in Loop: Header=BB9_5 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_add_i32 s42, s42, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s42, s35
	s_cbranch_scc0 .LBB9_151
	s_branch .LBB9_153
.LBB9_40:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s40
.LBB9_41:                               ;   in Loop: Header=BB9_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s13
	ds_store_2addr_stride64_b32 v43, v11, v39 offset1:4
	ds_store_2addr_stride64_b32 v43, v50, v51 offset0:8 offset1:12
	ds_store_b32 v43, v52 offset:4096
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s3
	s_cbranch_execz .LBB9_43
; %bb.42:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v43 offset1:2
	ds_load_2addr_stride64_b32 v[19:20], v43 offset0:4 offset1:6
	ds_load_2addr_stride64_b32 v[30:31], v43 offset0:8 offset1:10
	ds_load_2addr_stride64_b32 v[50:51], v43 offset0:12 offset1:14
	ds_load_2addr_stride64_b32 v[52:53], v43 offset0:16 offset1:18
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_43:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s4
	s_cbranch_execz .LBB9_45
; %bb.44:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v43 offset1:1
	ds_load_2addr_stride64_b32 v[19:20], v43 offset0:4 offset1:5
	ds_load_2addr_stride64_b32 v[30:31], v43 offset0:8 offset1:9
	ds_load_2addr_stride64_b32 v[50:51], v43 offset0:12 offset1:13
	ds_load_2addr_stride64_b32 v[52:53], v43 offset0:16 offset1:17
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_45:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s5
	s_cbranch_execz .LBB9_47
; %bb.46:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[15:16], v43 offset1:32
	ds_load_2addr_b32 v[19:20], v45 offset1:32
	ds_load_2addr_b32 v[30:31], v46 offset1:32
	ds_load_2addr_b32 v[50:51], v47 offset1:32
	ds_load_2addr_b32 v[52:53], v48 offset1:32
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_47:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s6
	s_cbranch_execz .LBB9_49
; %bb.48:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[15:16], v43 offset1:16
	ds_load_2addr_b32 v[19:20], v45 offset1:16
	ds_load_2addr_b32 v[30:31], v46 offset1:16
	ds_load_2addr_b32 v[50:51], v47 offset1:16
	ds_load_2addr_b32 v[52:53], v48 offset1:16
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_49:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s7
	s_cbranch_execz .LBB9_51
; %bb.50:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[15:16], v43 offset1:8
	ds_load_2addr_b32 v[19:20], v45 offset1:8
	ds_load_2addr_b32 v[30:31], v46 offset1:8
	ds_load_2addr_b32 v[50:51], v47 offset1:8
	ds_load_2addr_b32 v[52:53], v48 offset1:8
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_51:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s8
	s_cbranch_execz .LBB9_53
; %bb.52:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[15:16], v43 offset1:4
	ds_load_2addr_b32 v[19:20], v45 offset1:4
	ds_load_2addr_b32 v[30:31], v46 offset1:4
	ds_load_2addr_b32 v[50:51], v47 offset1:4
	ds_load_2addr_b32 v[52:53], v48 offset1:4
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_53:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s9
	s_cbranch_execz .LBB9_55
; %bb.54:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[15:16], v43 offset1:2
	ds_load_2addr_b32 v[19:20], v45 offset1:2
	ds_load_2addr_b32 v[30:31], v46 offset1:2
	ds_load_2addr_b32 v[50:51], v47 offset1:2
	ds_load_2addr_b32 v[52:53], v48 offset1:2
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v20, v19 :: v_dual_add_f32 v16, v31, v30
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v19, v51, v50 :: v_dual_add_f32 v20, v53, v52
	ds_store_2addr_stride64_b32 v43, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v43, v16, v19 offset0:8 offset1:12
	ds_store_b32 v43, v20 offset:4096
.LBB9_55:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB9_57
; %bb.56:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v43 offset1:4
	ds_load_b32 v11, v34 offset:32772
	ds_load_b32 v19, v43 offset:4096
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v11, v11, v15
	ds_store_b32 v43, v11
	ds_load_b32 v11, v34 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v16
	ds_store_b32 v43, v11 offset:1024
	ds_load_b32 v11, v34 offset:34820
	ds_load_2addr_stride64_b32 v[15:16], v43 offset0:8 offset1:12
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v15
	ds_store_b32 v43, v11 offset:2048
	ds_load_b32 v11, v34 offset:35844
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v16
	ds_store_b32 v43, v11 offset:3072
	ds_load_b32 v11, v34 offset:36868
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v19
	ds_store_b32 v43, v11 offset:4096
.LBB9_57:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_sub_nc_u32_e32 v11, s55, v32
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_min_i32_e32 v11, v29, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cvt_f32_i32_e32 v11, v11
	v_max_f32_e32 v11, 1.0, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v15, null, v11, v11, 1.0
	v_rcp_f32_e32 v16, v15
	s_waitcnt_depctr 0xfff
	v_fma_f32 v19, -v15, v16, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v16, v19, v16
	v_div_scale_f32 v19, vcc_lo, 1.0, v11, 1.0
	v_mul_f32_e32 v20, v19, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v30, -v15, v20, v19
	v_fmac_f32_e32 v20, v30, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v15, -v15, v20, v19
	v_div_fmas_f32 v15, v15, v16, v20
	s_delay_alu instid0(VALU_DEP_1)
	v_div_fixup_f32 v39, v15, v11, 1.0
	s_and_saveexec_b32 s40, s2
	s_cbranch_execz .LBB9_75
; %bb.58:                               ;   in Loop: Header=BB9_5 Depth=1
	global_load_b64 v[15:16], v34, s[50:51] offset:40
	ds_load_b32 v11, v34 offset:36864
	s_mov_b32 s12, -1
	s_waitcnt lgkmcnt(0)
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v11
	s_cbranch_vccz .LBB9_60
; %bb.59:                               ;   in Loop: Header=BB9_5 Depth=1
	s_lshl_b32 s12, s42, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s13, s12, 31
	s_lshl_b64 s[12:13], s[12:13], 2
	s_waitcnt vmcnt(0)
	v_add_co_u32 v19, vcc_lo, v15, s12
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v20, null, s13, v16, vcc_lo
	s_mov_b32 s12, 0
	flat_store_b64 v[19:20], v[33:34]
	ds_store_b32 v34, v33 offset:37892
.LBB9_60:                               ;   in Loop: Header=BB9_5 Depth=1
	v_mov_b32_e32 v11, 0
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccnz .LBB9_74
; %bb.61:                               ;   in Loop: Header=BB9_5 Depth=1
	s_ashr_i32 s43, s42, 31
	v_mul_f32_e32 v12, v12, v40
	s_lshl_b64 s[50:51], s[42:43], 2
	s_lshl_b64 s[12:13], s[42:43], 1
	v_add_co_u32 v19, vcc_lo, v25, s50
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v20, null, s51, v26, vcc_lo
	s_add_u32 s48, s20, s48
	s_addc_u32 s49, s21, s49
	global_load_b32 v11, v34, s[48:49]
	flat_load_b32 v51, v[19:20]
	global_load_b32 v52, v34, s[44:45] offset:72
	v_add_co_u32 v25, vcc_lo, v27, s12
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, s13, v28, vcc_lo
	ds_load_2addr_stride64_b32 v[30:31], v34 offset0:128 offset1:132
	v_sub_f32_e32 v27, 1.0, v22
	v_max_f32_e32 v28, v38, v38
	flat_load_u16 v50, v[25:26]
	s_waitcnt lgkmcnt(1)
	v_mul_f32_e32 v53, v39, v30
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v30, v27, v53
	s_waitcnt vmcnt(2)
	v_fmac_f32_e32 v30, v22, v51
	v_fmac_f32_e32 v27, v22, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v11, v27, v28
	v_div_scale_f32 v22, null, v11, v11, v30
	v_div_scale_f32 v51, vcc_lo, v30, v11, v30
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v38, v22
	s_waitcnt_depctr 0xfff
	v_fma_f32 v27, -v22, v38, 1.0
	v_fmac_f32_e32 v38, v27, v38
	ds_load_2addr_stride64_b32 v[27:28], v34 offset0:136 offset1:140
	v_mul_f32_e32 v54, v51, v38
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v55, -v22, v54, v51
	v_fmac_f32_e32 v54, v55, v38
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_fma_f32 v22, -v22, v54, v51
	s_waitcnt vmcnt(1) lgkmcnt(0)
	v_fmac_f32_e32 v52, v39, v27
	v_div_fmas_f32 v22, v22, v38, v54
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v27, 0, v52
	v_div_fixup_f32 v11, v22, v11, v30
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v22, 0x4f800000, v27
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v27
	v_dual_add_f32 v11, v24, v11 :: v_dual_cndmask_b32 v22, v27, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_add_f32_e32 v27, v37, v11
	v_sqrt_f32_e32 v38, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v51, null, v27, v27, v53
	v_rcp_f32_e32 v52, v51
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v54, -1, v38
	v_add_nc_u32_e32 v55, 1, v38
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v56, -v54, v38, v22
	v_fma_f32 v57, -v55, v38, v22
	v_fma_f32 v58, -v51, v52, 1.0
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cmp_ge_f32_e64 s12, 0, v56
	v_cmp_lt_f32_e64 s13, 0, v57
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fmac_f32_e32 v52, v58, v52
	v_cndmask_b32_e64 v38, v38, v54, s12
	v_div_scale_f32 v54, s12, v53, v27, v53
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v38, v38, v55, s13
	v_dual_mul_f32 v55, v54, v52 :: v_dual_mul_f32 v56, 0x37800000, v38
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v57, -v51, v55, v54
	v_cndmask_b32_e32 v38, v38, v56, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v22, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v22, v38, v22, vcc_lo
	s_mov_b32 vcc_lo, s12
	s_mov_b32 s12, exec_lo
	v_max_f32_e32 v12, v22, v12
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v12, v9, v12 :: v_dual_mov_b32 v9, 1.0
	v_fmac_f32_e32 v55, v57, v52
	v_fma_f32 v38, -v51, v55, v54
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v22, v38, v52, v55
	v_div_fixup_f32 v22, v22, v27, v53
	v_mul_f32_e32 v27, v12, v12
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_nle_f32_e32 v22, v27
	s_cbranch_execz .LBB9_63
; %bb.62:                               ;   in Loop: Header=BB9_5 Depth=1
	v_add_f32_e32 v9, v37, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v9, 0, v9
	v_mul_f32_e32 v22, 0x4b800000, v9
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v9, v9, v22, vcc_lo
	v_rsq_f32_e32 v9, v9
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v22, 0x45800000, v9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v9, v9, v22, vcc_lo
	v_mul_f32_e32 v9, v12, v9
.LBB9_63:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_mul_f32_e32 v27, v39, v31
	s_waitcnt vmcnt(0)
	v_dual_sub_f32 v12, 1.0, v23 :: v_dual_lshlrev_b32 v31, 16, v50
	v_dual_max_f32 v11, v11, v11 :: v_dual_max_f32 v10, v10, v10
	s_lshl_b32 s48, s42, 1
	v_mul_f32_e32 v28, v39, v28
	s_ashr_i32 s49, s48, 31
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_4) | instid1(VALU_DEP_4)
	v_max_f32_e32 v11, 0, v11
	v_mul_f32_e32 v22, v12, v27
	v_add_f32_e32 v12, v24, v30
	v_max_f32_e32 v37, v24, v24
	v_cmp_gt_f32_e64 s12, v28, v13
	v_fmac_f32_e32 v22, v23, v31
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v12, v12, v37
	v_add_f32_e32 v23, v24, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v24, null, v12, v12, v23
	v_rcp_f32_e32 v31, v24
	s_waitcnt_depctr 0xfff
	v_fma_f32 v37, -v24, v31, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v31, v37, v31
	v_div_scale_f32 v38, vcc_lo, v23, v12, v23
	v_mul_f32_e32 v37, v38, v31
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v40, -v24, v37, v38
	v_fmac_f32_e32 v37, v40, v31
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_fma_f32 v24, -v24, v37, v38
	v_mul_f32_e32 v38, 0x4b800000, v11
	v_div_fmas_f32 v24, v24, v31, v37
	ds_load_b32 v31, v34 offset:37904
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v11
	v_div_fixup_f32 v12, v24, v12, v23
	v_cndmask_b32_e32 v11, v11, v38, vcc_lo
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_3)
	v_cmp_gt_f32_e64 s13, v12, v14
	v_and_b32_e32 v14, 0x7f800000, v22
	v_rsq_f32_e32 v11, v11
	s_and_b32 s12, s12, s13
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_3) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v12, 1.0, 0.5, s12
	v_max_f32_e32 v9, v9, v9
	s_lshl_b64 s[12:13], s[48:49], 2
	s_waitcnt lgkmcnt(0)
	v_mul_f32_e32 v24, v12, v31
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v23, 0x45800000, v11
	v_min_f32_e32 v13, v9, v10
	v_add_co_u32 v9, s12, v15, s12
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v10, null, s13, v16, s12
	v_dual_cndmask_b32 v12, v11, v23 :: v_dual_mul_f32 v11, v13, v24
	v_readfirstlane_b32 s12, v27
	s_mov_b32 s13, exec_lo
	flat_store_b64 v[9:10], v[11:12]
	flat_store_b32 v[19:20], v30
                                        ; implicit-def: $vgpr12
	v_cmpx_ne_u32_e32 0x7f800000, v14
	s_xor_b32 s13, exec_lo, s13
; %bb.64:                               ;   in Loop: Header=BB9_5 Depth=1
	v_bfe_u32 v12, v22, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v12, v22, v12, 0x7fff
                                        ; implicit-def: $vgpr22
; %bb.65:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_saveexec_b32 s13, s13
; %bb.66:                               ;   in Loop: Header=BB9_5 Depth=1
	v_and_b32_e32 v12, 0xffff, v22
	v_or_b32_e32 v13, 0x10000, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v12
	v_cndmask_b32_e32 v12, v13, v22, vcc_lo
; %bb.67:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	v_add_co_u32 v13, vcc_lo, v35, s50
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v14, null, s51, v36, vcc_lo
	s_and_not1_b32 vcc_lo, exec_lo, s34
	flat_store_d16_hi_b16 v[25:26], v12
	flat_store_b32 v[13:14], v49
	s_cbranch_vccnz .LBB9_73
; %bb.68:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_b32 s13, s12, 0x7f800000
	s_mov_b32 s43, -1
	s_cmp_eq_u32 s13, 0x7f800000
                                        ; implicit-def: $sgpr13
	s_cbranch_scc1 .LBB9_70
; %bb.69:                               ;   in Loop: Header=BB9_5 Depth=1
	s_bfe_u32 s13, s12, 0x10010
	s_mov_b32 s43, 0
	s_add_i32 s13, s12, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s13, 0x7fff
.LBB9_70:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB9_72
; %bb.71:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_b32 s13, s12, 0xffff
	s_or_b32 s43, s12, 0x10000
	s_cmp_eq_u32 s13, 0
	s_cselect_b32 s13, s12, s43
.LBB9_72:                               ;   in Loop: Header=BB9_5 Depth=1
	s_add_i32 s48, s42, s35
	v_mov_b32_e32 v12, s13
	s_ashr_i32 s49, s48, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[48:49], s[48:49], 1
	s_add_u32 s12, s30, s48
	s_addc_u32 s13, s31, s49
	global_store_d16_hi_b16 v34, v12, s[12:13]
.LBB9_73:                               ;   in Loop: Header=BB9_5 Depth=1
	ds_store_b32 v34, v11 offset:37892
	flat_load_b32 v11, v[9:10] offset:4
.LBB9_74:                               ;   in Loop: Header=BB9_5 Depth=1
	global_load_b32 v10, v34, s[44:45] offset:24
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b64 v34, v[10:11] offset:37896
.LBB9_75:                               ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s40
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v22, v34 offset:37892
	s_mov_b32 s12, -1
                                        ; implicit-def: $vgpr27
                                        ; implicit-def: $vgpr28
                                        ; implicit-def: $vgpr9_vgpr10_vgpr11_vgpr12_vgpr13_vgpr14_vgpr15_vgpr16
	s_waitcnt lgkmcnt(0)
	v_cmp_le_f32_e32 vcc_lo, 0, v22
	s_cbranch_vccnz .LBB9_78
; %bb.76:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccz .LBB9_110
.LBB9_77:                               ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB9_127
	s_branch .LBB9_150
.LBB9_78:                               ;   in Loop: Header=BB9_5 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v27, 0 :: v_dual_mov_b32 v28, 0
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_and_saveexec_b32 s40, s11
	s_cbranch_execz .LBB9_109
; %bb.79:                               ;   in Loop: Header=BB9_5 Depth=1
	v_dual_mov_b32 v28, 0 :: v_dual_add_nc_u32 v9, v0, v32
	ds_load_b64 v[19:20], v34 offset:37896
	v_mul_f32_e64 v30, v22, -v21
	v_mov_b32_e32 v27, 0
	v_ashrrev_i32_e32 v10, 31, v9
	v_mov_b32_e32 v31, v41
	v_mov_b32_e32 v35, v0
	s_cmp_lt_u32 s46, 8
	s_mov_b32 s43, 0
	v_lshlrev_b64 v[11:12], 1, v[9:10]
	v_lshlrev_b64 v[9:10], 2, v[9:10]
	s_cselect_b32 s12, -1, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v21, vcc_lo, v17, v11
	v_add_co_ci_u32_e64 v22, null, v18, v12, vcc_lo
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v23, vcc_lo, v17, v9
	v_add_co_ci_u32_e64 v24, null, v18, v10, vcc_lo
	v_mov_b32_e32 v16, v8
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v15, v7
	v_mov_b32_e32 v12, v4
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_mov_b32_e32 v11, v3
	v_mov_b32_e32 v9, v1
	s_branch .LBB9_83
.LBB9_80:                               ;   in Loop: Header=BB9_83 Depth=2
	s_or_b32 exec_lo, exec_lo, s47
	s_delay_alu instid0(VALU_DEP_1)
	v_and_b32_e32 v36, 0xffff0000, v36
.LBB9_81:                               ;   in Loop: Header=BB9_83 Depth=2
	s_mov_b32 m0, s46
	v_sub_f32_e32 v25, v25, v26
	v_movrels_b32_e32 v37, v9
	v_dual_mov_b32 v56, v16 :: v_dual_mov_b32 v55, v15
	v_dual_mov_b32 v50, v10 :: v_dual_mov_b32 v49, v9
	s_delay_alu instid0(VALU_DEP_3)
	v_fmac_f32_e32 v37, v36, v36
	v_fma_f32 v26, v26, v26, v28
	v_fma_f32 v25, v25, v25, v27
	v_dual_mov_b32 v54, v14 :: v_dual_mov_b32 v53, v13
	v_dual_mov_b32 v52, v12 :: v_dual_mov_b32 v51, v11
	v_movreld_b32_e32 v49, v37
	v_cndmask_b32_e64 v28, v26, v28, s10
	v_cndmask_b32_e64 v16, v16, v56, s12
	v_cndmask_b32_e64 v15, v15, v55, s12
	v_cndmask_b32_e64 v14, v14, v54, s12
	v_cndmask_b32_e64 v13, v13, v53, s12
	v_cndmask_b32_e64 v12, v12, v52, s12
	v_cndmask_b32_e64 v11, v11, v51, s12
	v_cndmask_b32_e64 v10, v10, v50, s12
	v_cndmask_b32_e64 v9, v9, v49, s12
	v_cndmask_b32_e64 v27, v25, v27, s10
.LBB9_82:                               ;   in Loop: Header=BB9_83 Depth=2
	s_or_b32 exec_lo, exec_lo, s13
	v_add_nc_u32_e32 v35, 0x100, v35
	v_add_co_u32 v21, vcc_lo, 0x200, v21
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v22, null, 0, v22, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v35, v29
	v_add_co_u32 v23, s13, 0x400, v23
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v24, null, 0, v24, s13
	v_add_nc_u32_e32 v31, 0x400, v31
	s_or_b32 s43, vcc_lo, s43
	s_and_not1_b32 exec_lo, exec_lo, s43
	s_cbranch_execz .LBB9_108
.LBB9_83:                               ;   Parent Loop BB9_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v25, v32, v35
	s_mov_b32 s13, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s55, v25
	s_cbranch_execz .LBB9_82
; %bb.84:                               ;   in Loop: Header=BB9_83 Depth=2
	ds_load_2addr_stride64_b32 v[25:26], v31 offset1:64
	s_mov_b32 s49, -1
	s_mov_b32 s47, 0
	s_cmp_lt_i32 s56, 1
	s_mov_b32 s48, 0
	s_waitcnt lgkmcnt(0)
	v_dual_mul_f32 v36, v20, v25 :: v_dual_mul_f32 v25, v19, v26
	s_delay_alu instid0(VALU_DEP_1)
	v_fmac_f32_e32 v25, v30, v36
	s_cbranch_scc0 .LBB9_90
; %bb.85:                               ;   in Loop: Header=BB9_83 Depth=2
	s_and_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB9_97
.LBB9_86:                               ;   in Loop: Header=BB9_83 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s48
	s_cbranch_vccz .LBB9_98
.LBB9_87:                               ;   in Loop: Header=BB9_83 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccz .LBB9_99
.LBB9_88:                               ;   in Loop: Header=BB9_83 Depth=2
	s_cmp_lt_i32 s56, 2
	s_mov_b32 s47, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc0 .LBB9_100
.LBB9_89:                               ;   in Loop: Header=BB9_83 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccnz .LBB9_81
	s_branch .LBB9_103
.LBB9_90:                               ;   in Loop: Header=BB9_83 Depth=2
	s_cmp_eq_u32 s56, 1
	s_mov_b32 s48, -1
	s_cbranch_scc0 .LBB9_96
; %bb.91:                               ;   in Loop: Header=BB9_83 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v25
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s48, vcc_lo
	s_xor_b32 s48, exec_lo, s48
; %bb.92:                               ;   in Loop: Header=BB9_83 Depth=2
	v_bfe_u32 v36, v25, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v25, v36, 0x7fff
; %bb.93:                               ;   in Loop: Header=BB9_83 Depth=2
	s_and_not1_saveexec_b32 s48, s48
; %bb.94:                               ;   in Loop: Header=BB9_83 Depth=2
	v_and_b32_e32 v36, 0xffff, v25
	v_or_b32_e32 v37, 0x10000, v25
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v25, vcc_lo
; %bb.95:                               ;   in Loop: Header=BB9_83 Depth=2
	s_or_b32 exec_lo, exec_lo, s48
	s_mov_b32 s48, 0
	flat_store_d16_hi_b16 v[21:22], v36
.LBB9_96:                               ;   in Loop: Header=BB9_83 Depth=2
	s_branch .LBB9_86
.LBB9_97:                               ;   in Loop: Header=BB9_83 Depth=2
	s_cmp_lg_u32 s56, 0
	s_mov_b32 s47, -1
	s_cselect_b32 s48, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s48
	s_cbranch_vccnz .LBB9_87
.LBB9_98:                               ;   in Loop: Header=BB9_83 Depth=2
	v_cvt_f16_f32_e32 v36, v25
	flat_store_b16 v[21:22], v36
	s_cbranch_execnz .LBB9_88
.LBB9_99:                               ;   in Loop: Header=BB9_83 Depth=2
	flat_store_b32 v[23:24], v25
	s_cmp_lt_i32 s56, 2
	s_mov_b32 s47, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc1 .LBB9_89
.LBB9_100:                              ;   in Loop: Header=BB9_83 Depth=2
	v_mov_b32_e32 v36, v25
	s_cmp_eq_u32 s56, 2
	s_cbranch_scc0 .LBB9_102
; %bb.101:                              ;   in Loop: Header=BB9_83 Depth=2
	v_cvt_f16_f32_e32 v36, v25
	s_delay_alu instid0(VALU_DEP_1)
	v_cvt_f32_f16_e32 v36, v36
.LBB9_102:                              ;   in Loop: Header=BB9_83 Depth=2
	s_cbranch_execnz .LBB9_81
.LBB9_103:                              ;   in Loop: Header=BB9_83 Depth=2
	v_mov_b32_e32 v36, v25
	s_cmp_lg_u32 s56, 1
	s_cbranch_scc1 .LBB9_81
; %bb.104:                              ;   in Loop: Header=BB9_83 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v25
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s47, vcc_lo
	s_xor_b32 s47, exec_lo, s47
; %bb.105:                              ;   in Loop: Header=BB9_83 Depth=2
	v_bfe_u32 v36, v25, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v25, v36, 0x7fff
; %bb.106:                              ;   in Loop: Header=BB9_83 Depth=2
	s_and_not1_saveexec_b32 s47, s47
	s_cbranch_execz .LBB9_80
; %bb.107:                              ;   in Loop: Header=BB9_83 Depth=2
	v_and_b32_e32 v36, 0xffff, v25
	v_or_b32_e32 v37, 0x10000, v25
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v25, vcc_lo
	s_branch .LBB9_80
.LBB9_108:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s43
.LBB9_109:                              ;   in Loop: Header=BB9_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s40
	s_cbranch_execnz .LBB9_77
.LBB9_110:                              ;   in Loop: Header=BB9_5 Depth=1
	s_and_saveexec_b32 s12, s11
	s_cbranch_execz .LBB9_126
; %bb.111:                              ;   in Loop: Header=BB9_5 Depth=1
	v_add_nc_u32_e32 v9, v0, v32
	s_cmp_lt_u32 s46, 8
	s_mov_b32 s13, 0
	s_cselect_b32 s40, -1, 0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v10, 31, v9
	v_lshlrev_b64 v[11:12], 1, v[9:10]
	v_lshlrev_b64 v[13:14], 2, v[9:10]
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v9, vcc_lo, v17, v11
	v_add_co_ci_u32_e64 v10, null, v18, v12, vcc_lo
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v11, vcc_lo, v17, v13
	v_add_co_ci_u32_e64 v12, null, v18, v14, vcc_lo
	v_mov_b32_e32 v13, v0
	s_branch .LBB9_114
.LBB9_112:                              ;   in Loop: Header=BB9_114 Depth=2
	s_mov_b32 m0, s46
	v_movrels_b32_e32 v15, v1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v15, v14, v14
	v_movreld_b32_e32 v1, v15
.LBB9_113:                              ;   in Loop: Header=BB9_114 Depth=2
	s_or_b32 exec_lo, exec_lo, s11
	v_add_nc_u32_e32 v13, 0x100, v13
	v_add_co_u32 v9, vcc_lo, 0x200, v9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v10, null, 0, v10, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v13, v29
	v_add_co_u32 v11, s11, 0x400, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v12, null, 0, v12, s11
	s_or_b32 s13, vcc_lo, s13
	s_and_not1_b32 exec_lo, exec_lo, s13
	s_cbranch_execz .LBB9_125
.LBB9_114:                              ;   Parent Loop BB9_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v14, v32, v13
	v_cmp_gt_i32_e32 vcc_lo, s55, v14
	s_and_b32 s43, s40, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s11, s43
	s_cbranch_execz .LBB9_113
; %bb.115:                              ;   in Loop: Header=BB9_114 Depth=2
	s_mov_b32 s48, -1
	s_mov_b32 s43, 0
	s_cmp_lt_i32 s56, 1
	s_mov_b32 s47, 0
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB9_119
; %bb.116:                              ;   in Loop: Header=BB9_114 Depth=2
	s_and_b32 vcc_lo, exec_lo, s48
	s_cbranch_vccnz .LBB9_122
.LBB9_117:                              ;   in Loop: Header=BB9_114 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccz .LBB9_123
.LBB9_118:                              ;   in Loop: Header=BB9_114 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB9_112
	s_branch .LBB9_124
.LBB9_119:                              ;   in Loop: Header=BB9_114 Depth=2
	s_cmp_eq_u32 s56, 1
	s_mov_b32 s47, -1
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB9_121
; %bb.120:                              ;   in Loop: Header=BB9_114 Depth=2
	flat_load_u16 v14, v[9:10]
	s_mov_b32 s47, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v14, 16, v14
.LBB9_121:                              ;   in Loop: Header=BB9_114 Depth=2
	s_branch .LBB9_117
.LBB9_122:                              ;   in Loop: Header=BB9_114 Depth=2
	s_cmp_lg_u32 s56, 0
	s_mov_b32 s43, -1
	s_cselect_b32 s47, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s47
	s_cbranch_vccnz .LBB9_118
.LBB9_123:                              ;   in Loop: Header=BB9_114 Depth=2
	flat_load_u16 v14, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v14, v14
	s_cbranch_execnz .LBB9_112
.LBB9_124:                              ;   in Loop: Header=BB9_114 Depth=2
	flat_load_b32 v14, v[11:12]
	s_branch .LBB9_112
.LBB9_125:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
.LBB9_126:                              ;   in Loop: Header=BB9_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s12
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v28, 0 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v9, v1
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v27, 0
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB9_150
.LBB9_127:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_store_2addr_stride64_b32 v43, v27, v28 offset1:4
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s3
	s_cbranch_execz .LBB9_129
; %bb.128:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:2
	ds_load_b32 v3, v44 offset:512
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_129:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s4
	s_cbranch_execz .LBB9_131
; %bb.130:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:1
	ds_load_b32 v3, v44 offset:256
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_131:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s5
	s_cbranch_execz .LBB9_133
; %bb.132:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:32
	ds_load_b32 v3, v44 offset:128
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_133:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s6
	s_cbranch_execz .LBB9_135
; %bb.134:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:16
	ds_load_b32 v3, v44 offset:64
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_135:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s7
	s_cbranch_execz .LBB9_137
; %bb.136:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:8
	ds_load_b32 v3, v44 offset:32
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_137:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s8
	s_cbranch_execz .LBB9_139
; %bb.138:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:4
	ds_load_b32 v3, v44 offset:16
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_139:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s9
	s_cbranch_execz .LBB9_141
; %bb.140:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:2
	ds_load_b32 v3, v44 offset:8
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB9_141:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB9_143
; %bb.142:                              ;   in Loop: Header=BB9_5 Depth=1
	ds_load_b32 v3, v34 offset:32772
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v3, v1
	ds_store_b32 v43, v1
	ds_load_b32 v1, v34 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v43, v1 offset:1024
.LBB9_143:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB9_149
; %bb.144:                              ;   in Loop: Header=BB9_5 Depth=1
	global_load_b32 v3, v34, s[44:45] offset:72
	ds_load_2addr_stride64_b32 v[1:2], v34 offset0:128 offset1:132
	s_mov_b32 s40, -1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_fma_f32 v2, v39, v2, v3
	v_max_f32_e32 v3, v3, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v1, v39, v1 :: v_dual_max_f32 v2, v2, v3
	v_max_f32_e32 v1, 0, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_scale_f32 v3, null, v2, v2, v1
	v_div_scale_f32 v6, vcc_lo, v1, v2, v1
	v_rcp_f32_e32 v4, v3
	s_waitcnt_depctr 0xfff
	v_fma_f32 v5, -v3, v4, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v4, v5, v4
	v_mul_f32_e32 v5, v6, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v7, -v3, v5, v6
	v_fmac_f32_e32 v5, v7, v4
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v3, -v3, v5, v6
	v_div_fmas_f32 v3, v3, v4, v5
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v1, v3, v2, v1
	v_mul_f32_e32 v2, 0x4f800000, v1
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v1, v1, v2, vcc_lo
	v_sqrt_f32_e32 v2, v1
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v3, -1, v2
	v_add_nc_u32_e32 v4, 1, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v5, -v3, v2, v1
	v_fma_f32 v6, -v4, v2, v1
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s11, 0, v5
	v_cndmask_b32_e64 v2, v2, v3, s11
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_lt_f32_e64 s11, 0, v6
	v_cndmask_b32_e64 v2, v2, v4, s11
                                        ; implicit-def: $sgpr11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, 0x37800000, v2
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v1, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e32 v1, v2, v1, vcc_lo
	v_and_b32_e32 v2, 0x7f800000, v1
	v_readfirstlane_b32 s13, v1
	s_delay_alu instid0(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0x7f800000, v2
	s_cbranch_vccnz .LBB9_146
; %bb.145:                              ;   in Loop: Header=BB9_5 Depth=1
	s_bfe_u32 s11, s13, 0x10010
	s_mov_b32 s40, 0
	s_add_i32 s11, s13, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s11, 0x7fff
.LBB9_146:                              ;   in Loop: Header=BB9_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB9_148
; %bb.147:                              ;   in Loop: Header=BB9_5 Depth=1
	s_and_b32 s11, s13, 0xffff
	s_or_b32 s40, s13, 0x10000
	s_cmp_eq_u32 s11, 0
	s_cselect_b32 s11, s13, s40
.LBB9_148:                              ;   in Loop: Header=BB9_5 Depth=1
	s_ashr_i32 s43, s42, 31
	v_mov_b32_e32 v1, s11
	s_lshl_b64 s[44:45], s[42:43], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s44, s30, s44
	s_addc_u32 s45, s31, s45
	global_store_d16_hi_b16 v34, v1, s[44:45]
.LBB9_149:                              ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
.LBB9_150:                              ;   in Loop: Header=BB9_5 Depth=1
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_add_i32 s42, s42, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s42, s35
	s_cbranch_scc1 .LBB9_153
.LBB9_151:                              ;   in Loop: Header=BB9_5 Depth=1
	v_dual_mov_b32 v1, v9 :: v_dual_mov_b32 v2, v10
	v_dual_mov_b32 v3, v11 :: v_dual_mov_b32 v4, v12
	v_dual_mov_b32 v5, v13 :: v_dual_mov_b32 v6, v14
	v_dual_mov_b32 v7, v15 :: v_dual_mov_b32 v8, v16
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s40, s41
	s_cbranch_vccz .LBB9_2
	s_branch .LBB9_5
.LBB9_152:
	v_mov_b32_e32 v9, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v10, v9
	v_mov_b32_e32 v11, v9
	v_mov_b32_e32 v12, v9
	v_mov_b32_e32 v13, v9
	v_mov_b32_e32 v14, v9
	v_mov_b32_e32 v15, v9
	v_mov_b32_e32 v16, v9
.LBB9_153:
	s_clause 0x1
	s_load_b64 s[8:9], s[0:1], 0x60
	s_load_b32 s12, s[0:1], 0x68
	v_lshl_or_b32 v2, v0, 2, 0x8000
	v_cmp_gt_u32_e64 s0, 64, v0
	v_cmp_gt_u32_e64 s1, 32, v0
	v_cmp_gt_u32_e64 s2, 16, v0
	v_cmp_gt_u32_e64 s3, 8, v0
	v_cmp_gt_u32_e64 s4, 4, v0
	v_cmp_gt_u32_e64 s5, 2, v0
	v_cmp_eq_u32_e64 s6, 0, v0
	v_mov_b32_e32 v3, 0
	s_mov_b32 s13, 0
	v_cmp_gt_u32_e32 vcc_lo, 0x80, v0
	s_branch .LBB9_155
.LBB9_154:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s14
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s13, 8
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB9_175
.LBB9_155:                              ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB9_174 Depth 2
	s_mov_b32 m0, s13
	v_movrels_b32_e32 v0, v9
	ds_store_b32 v2, v0
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB9_157
; %bb.156:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_stride64_b32 v[0:1], v2 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_157:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB9_159
; %bb.158:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_stride64_b32 v[0:1], v2 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_159:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB9_161
; %bb.160:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_b32 v[0:1], v2 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_161:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB9_163
; %bb.162:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_b32 v[0:1], v2 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_163:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB9_165
; %bb.164:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_b32 v[0:1], v2 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_165:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB9_167
; %bb.166:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_b32 v[0:1], v2 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_167:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB9_169
; %bb.168:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_2addr_b32 v[0:1], v2 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v1, v0
	ds_store_b32 v2, v0
.LBB9_169:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB9_171
; %bb.170:                              ;   in Loop: Header=BB9_155 Depth=1
	ds_load_b32 v0, v3 offset:32772
	ds_load_b32 v1, v2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v0, v1
	ds_store_b32 v2, v0
.LBB9_171:                              ;   in Loop: Header=BB9_155 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v0, v3 offset:32768
	s_waitcnt lgkmcnt(0)
	v_cmp_neq_f32_e64 s7, 0, v0
	s_and_b32 s7, s6, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s14, s7
	s_cbranch_execz .LBB9_154
; %bb.172:                              ;   in Loop: Header=BB9_155 Depth=1
	s_mov_b32 s16, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v1, s16, 0
	v_cmp_eq_u32_e64 s7, 0, v1
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB9_154
; %bb.173:                              ;   in Loop: Header=BB9_155 Depth=1
	s_mul_i32 s7, s13, s12
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s10, s7, s15
	s_ashr_i32 s11, s10, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[10:11], 2
	s_add_u32 s10, s8, s10
	s_addc_u32 s11, s9, s11
	s_bcnt1_i32_b32 s7, s16
	global_load_b32 v1, v3, s[10:11]
	v_cvt_f32_ubyte0_e32 v4, s7
	s_mov_b32 s16, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v4, v0, v4
.LBB9_174:                              ;   Parent Loop BB9_155 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v0, v1, v4
	global_atomic_cmpswap_b32 v0, v3, v[0:1], s[10:11] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v0, v1
	v_mov_b32_e32 v1, v0
	s_or_b32 s16, s7, s16
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s16
	s_cbranch_execnz .LBB9_174
	s_branch .LBB9_154
.LBB9_175:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
		.amdhsa_group_segment_fixed_size 37908
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 368
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 64
		.amdhsa_next_free_sgpr 68
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 63
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end9:
	.size	_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i, .Lfunc_end9-_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
                                        ; -- End function
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.num_vgpr, 64
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.num_agpr, 0
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.numbered_sgpr, 68
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.private_seg_size, 0
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.uses_vcc, 1
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.uses_flat_scratch, 0
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.has_dyn_sized_stack, 0
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.has_recursion, 0
	.set _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 8140
; TotalNumSgprs: 70
; NumVgprs: 64
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 37908 bytes/workgroup (compile time only)
; SGPRBlocks: 8
; VGPRBlocks: 7
; NumSGPRsForWavesPerEU: 70
; NumVGPRsForWavesPerEU: 64
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.protected	_Z16blapo_ine_reducePfPKfS1_S_S_i ; -- Begin function _Z16blapo_ine_reducePfPKfS1_S_S_i
	.globl	_Z16blapo_ine_reducePfPKfS1_S_S_i
	.p2align	8
	.type	_Z16blapo_ine_reducePfPKfS1_S_S_i,@function
_Z16blapo_ine_reducePfPKfS1_S_S_i:      ; @_Z16blapo_ine_reducePfPKfS1_S_S_i
; %bb.0:
	s_clause 0x2
	s_load_b32 s14, s[0:1], 0x28
	s_load_b64 s[12:13], s[0:1], 0x20
	s_load_b256 s[4:11], s[0:1], 0x0
	v_mov_b32_e32 v3, 0
	s_mov_b32 s2, s15
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e64 s0, s14, v0
	s_and_saveexec_b32 s3, s0
	s_cbranch_execz .LBB10_4
; %bb.1:
	v_mad_u64_u32 v[1:2], null, s14, s2, v[0:1]
	v_dual_mov_b32 v3, 0 :: v_dual_mov_b32 v4, v0
	s_mov_b32 s15, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v2, 31, v1
	v_lshlrev_b64 v[1:2], 2, v[1:2]
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v1, vcc_lo, s4, v1
	v_add_co_ci_u32_e64 v2, null, s5, v2, vcc_lo
.LBB10_2:                               ; =>This Inner Loop Header: Depth=1
	global_load_b32 v5, v[1:2], off
	v_add_nc_u32_e32 v4, 0x100, v4
	v_add_co_u32 v1, vcc_lo, 0x400, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_4) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v2, null, 0, v2, vcc_lo
	s_waitcnt vmcnt(0)
	v_add_f32_e32 v3, v3, v5
	v_cmp_le_i32_e64 s1, s14, v4
	s_or_b32 s15, s1, s15
	s_and_not1_b32 exec_lo, exec_lo, s15
	s_cbranch_execnz .LBB10_2
; %bb.3:
	s_or_b32 exec_lo, exec_lo, s15
.LBB10_4:
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s3
	v_lshlrev_b32_e32 v1, 2, v0
	s_mov_b32 s1, exec_lo
	ds_store_b32 v1, v3
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 0x80, v0
	s_cbranch_execz .LBB10_6
; %bb.5:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_6:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 64, v0
	s_cbranch_execz .LBB10_8
; %bb.7:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_8:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 32, v0
	s_cbranch_execz .LBB10_10
; %bb.9:
	ds_load_2addr_b32 v[2:3], v1 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_10:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 16, v0
	s_cbranch_execz .LBB10_12
; %bb.11:
	ds_load_2addr_b32 v[2:3], v1 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_12:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 8, v0
	s_cbranch_execz .LBB10_14
; %bb.13:
	ds_load_2addr_b32 v[2:3], v1 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_14:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 4, v0
	s_cbranch_execz .LBB10_16
; %bb.15:
	ds_load_2addr_b32 v[2:3], v1 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_16:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 2, v0
	s_cbranch_execz .LBB10_18
; %bb.17:
	ds_load_2addr_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB10_18:
	s_or_b32 exec_lo, exec_lo, s1
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s1, vcc_lo
	s_cbranch_execz .LBB10_20
; %bb.19:
	v_mov_b32_e32 v2, 0
	ds_load_b32 v2, v2 offset:4
	ds_load_b32 v3, v1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v2, v3
	ds_store_b32 v1, v2
.LBB10_20:
	s_or_b32 exec_lo, exec_lo, s1
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s15, vcc_lo
	s_cbranch_execz .LBB10_22
; %bb.21:
	v_mov_b32_e32 v1, 0
	s_ashr_i32 s3, s2, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[16:17], s[2:3], 2
	s_add_u32 s10, s10, s16
	ds_load_b32 v2, v1
	s_addc_u32 s11, s11, s17
	s_add_u32 s6, s6, s16
	s_addc_u32 s7, s7, s17
	s_waitcnt lgkmcnt(0)
	global_store_b32 v1, v2, s[10:11]
	global_load_b32 v3, v1, s[6:7]
	s_mul_i32 s6, s2, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s7, s6, 31
	s_lshl_b64 s[6:7], s[6:7], 2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_3) | instid1(VALU_DEP_1)
	s_add_u32 s6, s8, s6
	s_addc_u32 s7, s9, s7
	s_waitcnt vmcnt(0)
	v_max_f32_e32 v3, v3, v3
	v_max_f32_e32 v3, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_div_scale_f32 v5, null, v3, v3, v2
	v_div_scale_f32 v8, vcc_lo, v2, v3, v2
	v_rcp_f32_e32 v6, v5
	s_waitcnt_depctr 0xfff
	v_fma_f32 v7, -v5, v6, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_4) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v6, v7, v6
	global_load_b32 v4, v1, s[6:7] offset:72
	s_add_u32 s6, s12, s16
	s_addc_u32 s7, s13, s17
	v_mul_f32_e32 v7, v8, v6
	v_fma_f32 v9, -v5, v7, v8
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v7, v9, v6
	v_fma_f32 v5, -v5, v7, v8
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_fmas_f32 v5, v5, v6, v7
	v_div_fixup_f32 v2, v5, v3, v2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_f32_e32 v2, v4, v2
	v_max_f32_e32 v2, 0, v2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v3, 0x4f800000, v2
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v2
	v_cndmask_b32_e32 v2, v2, v3, vcc_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_3) | instid1(VALU_DEP_2)
	v_sqrt_f32_e32 v3, v2
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v4, -1, v3
	v_add_nc_u32_e32 v5, 1, v3
	v_fma_f32 v6, -v4, v3, v2
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v7, -v5, v3, v2
	v_cmp_ge_f32_e64 s1, 0, v6
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cndmask_b32_e64 v3, v3, v4, s1
	v_cmp_lt_f32_e64 s1, 0, v7
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v3, v3, v5, s1
	v_mul_f32_e32 v4, 0x37800000, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e32 v3, v3, v4, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v2, 0x260
	v_cndmask_b32_e32 v2, v3, v2, vcc_lo
	global_store_b32 v1, v2, s[6:7]
.LBB10_22:
	s_or_b32 exec_lo, exec_lo, s15
	s_and_saveexec_b32 s1, s0
	s_cbranch_execz .LBB10_25
; %bb.23:
	v_mad_u64_u32 v[1:2], null, s14, s2, v[0:1]
	v_mov_b32_e32 v3, 0
	s_mov_b32 s1, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v2, 31, v1
	v_lshlrev_b64 v[1:2], 2, v[1:2]
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v1, vcc_lo, s4, v1
	v_add_co_ci_u32_e64 v2, null, s5, v2, vcc_lo
.LBB10_24:                              ; =>This Inner Loop Header: Depth=1
	v_add_nc_u32_e32 v0, 0x100, v0
	global_store_b32 v[1:2], v3, off
	v_add_co_u32 v1, s0, 0x400, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v2, null, 0, v2, s0
	v_cmp_le_i32_e32 vcc_lo, s14, v0
	s_or_b32 s1, vcc_lo, s1
	s_and_not1_b32 exec_lo, exec_lo, s1
	s_cbranch_execnz .LBB10_24
.LBB10_25:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z16blapo_ine_reducePfPKfS1_S_S_i
		.amdhsa_group_segment_fixed_size 1024
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 44
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_wavefront_size32 1
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 10
		.amdhsa_next_free_sgpr 18
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_workgroup_processor_mode 1
		.amdhsa_memory_ordered 1
		.amdhsa_forward_progress 1
		.amdhsa_shared_vgpr_count 0
		.amdhsa_inst_pref_size 10
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text
.Lfunc_end10:
	.size	_Z16blapo_ine_reducePfPKfS1_S_S_i, .Lfunc_end10-_Z16blapo_ine_reducePfPKfS1_S_S_i
                                        ; -- End function
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.num_vgpr, 10
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.num_agpr, 0
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.numbered_sgpr, 18
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.private_seg_size, 0
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.uses_vcc, 1
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.uses_flat_scratch, 0
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.has_dyn_sized_stack, 0
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.has_recursion, 0
	.set _Z16blapo_ine_reducePfPKfS1_S_S_i.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 1208
; TotalNumSgprs: 20
; NumVgprs: 10
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 1024 bytes/workgroup (compile time only)
; SGPRBlocks: 2
; VGPRBlocks: 1
; NumSGPRsForWavesPerEU: 20
; NumVGPRsForWavesPerEU: 10
; Occupancy: 16
; WaveLimiterHint : 0
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.text
	.p2alignl 7, 3214868480
	.fill 96, 4, 3214868480
	.section	.AMDGPU.gpr_maximums,"",@progbits
	.set amdgpu.max_num_vgpr, 0
	.set amdgpu.max_num_agpr, 0
	.set amdgpu.max_num_sgpr, 0
	.text
	.type	__hip_cuid_36328a15be7a058a,@object ; @__hip_cuid_36328a15be7a058a
	.section	.bss,"aw",@nobits
	.globl	__hip_cuid_36328a15be7a058a
__hip_cuid_36328a15be7a058a:
	.byte	0                               ; 0x0
	.size	__hip_cuid_36328a15be7a058a, 1

	.ident	"clang version 21.0.0git (git@github.com:AMD-Lightning-Internal/llvm-project 590b9320a5be90e40268759c6203c01fde121e68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym __hip_cuid_36328a15be7a058a
	.amdgpu_metadata
---
amdhsa.kernels:
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .offset:         8
        .size:           4
        .value_kind:     by_value
    .group_segment_fixed_size: 0
    .kernarg_segment_align: 8
    .kernarg_segment_size: 12
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z14blapo_rg_resetPfi
    .private_segment_fixed_size: 0
    .sgpr_count:     5
    .sgpr_spill_count: 0
    .symbol:         _Z14blapo_rg_resetPfi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     2
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .offset:         32
        .size:           4
        .value_kind:     by_value
      - .offset:         40
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         44
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         48
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         52
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         54
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         56
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         58
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         60
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         62
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         80
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         88
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         96
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         104
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 8192
    .kernarg_segment_align: 8
    .kernarg_segment_size: 296
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z13blapo_rg_tilePKxPKiiPfi
    .private_segment_fixed_size: 0
    .sgpr_count:     20
    .sgpr_spill_count: 0
    .symbol:         _Z13blapo_rg_tilePKxPKiiPfi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     24
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         16
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .offset:         32
        .size:           4
        .value_kind:     by_value
    .group_segment_fixed_size: 0
    .kernarg_segment_align: 8
    .kernarg_segment_size: 36
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z14blapo_rg_finalPKfS0_S0_Pfi
    .private_segment_fixed_size: 0
    .sgpr_count:     10
    .sgpr_spill_count: 0
    .symbol:         _Z14blapo_rg_finalPKfS0_S0_Pfi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     9
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         40
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         56
        .size:           8
        .value_kind:     global_buffer
      - .offset:         64
        .size:           4
        .value_kind:     by_value
      - .offset:         68
        .size:           4
        .value_kind:     by_value
      - .offset:         72
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         76
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         80
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         84
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         86
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         88
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         90
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         92
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         94
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         112
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         120
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         128
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         136
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 5128
    .kernarg_segment_align: 8
    .kernarg_segment_size: 328
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
    .private_segment_fixed_size: 0
    .sgpr_count:     50
    .sgpr_spill_count: 0
    .symbol:         _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     52
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         16
        .size:           8
        .value_kind:     global_buffer
      - .offset:         24
        .size:           4
        .value_kind:     by_value
    .group_segment_fixed_size: 0
    .kernarg_segment_align: 8
    .kernarg_segment_size: 28
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z13blapo_group_dPKfPfS1_i
    .private_segment_fixed_size: 0
    .sgpr_count:     10
    .sgpr_spill_count: 0
    .symbol:         _Z13blapo_group_dPKfPfS1_i.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     5
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .offset:         40
        .size:           4
        .value_kind:     by_value
      - .offset:         44
        .size:           4
        .value_kind:     by_value
      - .offset:         48
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         52
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         56
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         60
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         62
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         64
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         66
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         68
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         70
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         88
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         96
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         104
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         112
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 2064
    .kernarg_segment_align: 8
    .kernarg_segment_size: 304
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z12blapo_updatePKxPKiiPKfPvii
    .private_segment_fixed_size: 0
    .sgpr_count:     38
    .sgpr_spill_count: 0
    .symbol:         _Z12blapo_updatePKxPKiiPKfPvii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     27
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .offset:         20
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         40
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         56
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         64
        .size:           8
        .value_kind:     global_buffer
      - .offset:         72
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         76
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         80
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         84
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         86
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         88
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         90
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         92
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         94
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         112
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         120
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         128
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         136
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 8192
    .kernarg_segment_align: 8
    .kernarg_segment_size: 328
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
    .private_segment_fixed_size: 0
    .sgpr_count:     40
    .sgpr_spill_count: 0
    .symbol:         _Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     18
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         40
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         56
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         64
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         72
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         80
        .size:           8
        .value_kind:     global_buffer
      - .offset:         88
        .size:           4
        .value_kind:     by_value
      - .offset:         92
        .size:           4
        .value_kind:     by_value
      - .offset:         96
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         100
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         104
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         108
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         110
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         112
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         114
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         116
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         118
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         136
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         144
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         152
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         160
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 37908
    .kernarg_segment_align: 8
    .kernarg_segment_size: 352
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
    .private_segment_fixed_size: 0
    .sgpr_count:     64
    .sgpr_spill_count: 0
    .symbol:         _Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     56
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .offset:         40
        .size:           4
        .value_kind:     by_value
      - .offset:         44
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .offset:         56
        .size:           4
        .value_kind:     by_value
      - .offset:         64
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         68
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         72
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         76
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         78
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         80
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         82
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         84
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         86
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         104
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         112
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         120
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         128
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 3088
    .kernarg_segment_align: 8
    .kernarg_segment_size: 320
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z16blapo_update_inePKxPKiiPKfPviiPfi
    .private_segment_fixed_size: 0
    .sgpr_count:     43
    .sgpr_spill_count: 0
    .symbol:         _Z16blapo_update_inePKxPKiiPKfPviiPfi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     43
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .offset:         16
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         40
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         56
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         64
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         72
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         80
        .size:           8
        .value_kind:     global_buffer
      - .offset:         88
        .size:           4
        .value_kind:     by_value
      - .offset:         92
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         96
        .size:           8
        .value_kind:     global_buffer
      - .offset:         104
        .size:           4
        .value_kind:     by_value
      - .offset:         112
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         116
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         120
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         124
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         126
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         128
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         130
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         132
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         134
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         152
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         160
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         168
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         176
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 37908
    .kernarg_segment_align: 8
    .kernarg_segment_size: 368
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i
    .private_segment_fixed_size: 0
    .sgpr_count:     70
    .sgpr_spill_count: 0
    .symbol:         _Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     64
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
  - .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         16
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .offset:         40
        .size:           4
        .value_kind:     by_value
    .group_segment_fixed_size: 1024
    .kernarg_segment_align: 8
    .kernarg_segment_size: 44
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z16blapo_ine_reducePfPKfS1_S_S_i
    .private_segment_fixed_size: 0
    .sgpr_count:     20
    .sgpr_spill_count: 0
    .symbol:         _Z16blapo_ine_reducePfPKfS1_S_S_i.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     10
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
amdhsa.target:   amdgcn-amd-amdhsa--gfx1100
amdhsa.version:
  - 1
  - 2
...

	.end_amdgpu_metadata

# __CLANG_OFFLOAD_BUNDLE____END__ hip-amdgcn-amd-amdhsa--gfx1100

# __CLANG_OFFLOAD_BUNDLE____START__ host-x86_64-pc-windows-msvc-
	.def	@feat.00;
	.scl	3;
	.type	0;
	.endef
	.globl	@feat.00
.set @feat.00, 0
	.file	"blapo_ffi.cpp"
	.def	snor_blapo_set_workers;
	.scl	2;
	.type	32;
	.endef
	.text
	.globl	snor_blapo_set_workers          # -- Begin function snor_blapo_set_workers
	.p2align	4
snor_blapo_set_workers:                 # @snor_blapo_set_workers
# %bb.0:
	xorl	%eax, %eax
	testl	%ecx, %ecx
	cmovgl	%ecx, %eax
	movl	%eax, g_blapo_workers(%rip)
	retq
                                        # -- End function
	.def	snor_blapo_set_profile;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_set_profile          # -- Begin function snor_blapo_set_profile
	.p2align	4
snor_blapo_set_profile:                 # @snor_blapo_set_profile
.seh_proc snor_blapo_set_profile
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	subq	$32, %rsp
	.seh_stackalloc 32
	.seh_endprologue
	movl	%ecx, %esi
	testl	%ecx, %ecx
	je	.LBB1_3
# %bb.1:
	testb	$1, g_blapo_events_ready(%rip)
	jne	.LBB1_3
# %bb.2:
	leaq	g_blapo_ev(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+8(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+16(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+24(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+32(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+40(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+48(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+56(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+64(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+72(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+80(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+88(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+96(%rip), %rcx
	callq	hipEventCreate
	leaq	g_blapo_ev+104(%rip), %rcx
	callq	hipEventCreate
	movb	$1, g_blapo_events_ready(%rip)
.LBB1_3:
	testl	%esi, %esi
	setne	g_blapo_profile(%rip)
	.seh_startepilogue
	addq	$32, %rsp
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_profile_get;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_profile_get          # -- Begin function snor_blapo_profile_get
	.p2align	4
snor_blapo_profile_get:                 # @snor_blapo_profile_get
.seh_proc snor_blapo_profile_get
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$88, %rsp
	.seh_stackalloc 88
	movaps	%xmm7, 64(%rsp)                 # 16-byte Spill
	.seh_savexmm %xmm7, 64
	movaps	%xmm6, 48(%rsp)                 # 16-byte Spill
	.seh_savexmm %xmm6, 48
	.seh_endprologue
	xorps	%xmm0, %xmm0
	movups	%xmm0, 48(%rcx)
	movups	%xmm0, 32(%rcx)
	movups	%xmm0, 16(%rcx)
	movups	%xmm0, (%rcx)
	cmpb	$1, g_blapo_events_ready(%rip)
	jne	.LBB2_6
# %bb.1:
	movl	g_blapo_profile_nk(%rip), %r14d
	leal	-7(%r14), %eax
	cmpl	$-6, %eax
	jb	.LBB2_6
# %bb.2:
	movq	%rcx, %rsi
	xorps	%xmm0, %xmm0
	cvtsi2ss	%r14d, %xmm0
	movss	%xmm0, (%rcx)
	movl	$0, 40(%rsp)
	movl	$0, 36(%rsp)
	movq	g_blapo_ev(%rip), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	leaq	40(%rsp), %rcx
	callq	hipEventElapsedTime
	movq	g_blapo_ev+8(%rip), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	leaq	36(%rsp), %rcx
	callq	hipEventElapsedTime
	movss	40(%rsp), %xmm6                 # xmm6 = mem[0],zero,zero,zero
	movl	$0, 28(%rsi)
	movss	36(%rsp), %xmm7                 # xmm7 = mem[0],zero,zero,zero
	movaps	%xmm7, %xmm0
	subss	%xmm6, %xmm0
	movss	%xmm0, 4(%rsi)
	cmpq	$1, %r14
	je	.LBB2_5
# %bb.3:
	decq	%r14
	leaq	g_blapo_ev+24(%rip), %r15
	xorl	%r12d, %r12d
	leaq	40(%rsp), %rdi
	leaq	36(%rsp), %rbx
	.p2align	4
.LBB2_4:                                # =>This Inner Loop Header: Depth=1
	movl	$0, 40(%rsp)
	movl	$0, 36(%rsp)
	movq	-8(%r15), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	movq	%rdi, %rcx
	callq	hipEventElapsedTime
	movq	(%r15), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	movq	%rbx, %rcx
	callq	hipEventElapsedTime
	movss	40(%rsp), %xmm0                 # xmm0 = mem[0],zero,zero,zero
	movaps	%xmm0, %xmm1
	subss	%xmm7, %xmm1
	movss	%xmm1, 32(%rsi,%r12,4)
	movss	36(%rsp), %xmm7                 # xmm7 = mem[0],zero,zero,zero
	movaps	%xmm7, %xmm1
	subss	%xmm0, %xmm1
	movss	%xmm1, 8(%rsi,%r12,4)
	addq	$16, %r15
	incq	%r12
	cmpq	%r12, %r14
	jne	.LBB2_4
.LBB2_5:
	movl	$0, 44(%rsp)
	movq	g_blapo_ev+104(%rip), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	leaq	44(%rsp), %rcx
	callq	hipEventElapsedTime
	movss	44(%rsp), %xmm0                 # xmm0 = mem[0],zero,zero,zero
	subss	%xmm6, %xmm0
	movss	%xmm0, 60(%rsi)
.LBB2_6:
	movaps	48(%rsp), %xmm6                 # 16-byte Reload
	movaps	64(%rsp), %xmm7                 # 16-byte Reload
	.seh_startepilogue
	addq	$88, %rsp
	popq	%rbx
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_version;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_version              # -- Begin function snor_blapo_version
	.p2align	4
snor_blapo_version:                     # @snor_blapo_version
# %bb.0:
	movl	$25261214, %eax                 # imm = 0x181749E
	retq
                                        # -- End function
	.def	snor_blapo_abi_hash;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_abi_hash             # -- Begin function snor_blapo_abi_hash
	.p2align	4
snor_blapo_abi_hash:                    # @snor_blapo_abi_hash
# %bb.0:
	movl	$20261214, %eax                 # imm = 0x135295E
	retq
                                        # -- End function
	.def	"?__device_stub__blapo_rg_reset@@YAXPEAMH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_rg_reset@@YAXPEAMH@Z" # -- Begin function ?__device_stub__blapo_rg_reset@@YAXPEAMH@Z
	.p2align	4
"?__device_stub__blapo_rg_reset@@YAXPEAMH@Z": # @"?__device_stub__blapo_rg_reset@@YAXPEAMH@Z"
.seh_proc "?__device_stub__blapo_rg_reset@@YAXPEAMH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$136, %rsp
	.seh_stackalloc 136
	.seh_endprologue
	movl	%edx, 52(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 80(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 88(%rsp)
	leaq	120(%rsp), %rsi
	leaq	104(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rcx
	leaq	80(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$136, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z" # -- Begin function ?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z
	.p2align	4
"?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z": # @"?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
.seh_proc "?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$168, %rsp
	.seh_stackalloc 168
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	224(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	152(%rsp), %rsi
	leaq	136(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$168, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z" # -- Begin function ?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z
	.p2align	4
"?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z": # @"?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z"
.seh_proc "?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$168, %rsp
	.seh_stackalloc 168
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movq	%r8, 80(%rsp)
	movq	%rdx, 72(%rsp)
	movq	%rcx, 64(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	224(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	152(%rsp), %rsi
	leaq	136(%rsp), %rdi
	leaq	56(%rsp), %r8
	leaq	48(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	56(%rsp), %rax
	movq	48(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$168, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z" # -- Begin function ?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z
	.p2align	4
"?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z": # @"?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
.seh_proc "?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$216, %rsp
	.seh_stackalloc 216
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	272(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	280(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	288(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	296(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	304(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	312(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	200(%rsp), %rsi
	leaq	184(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$216, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z" # -- Begin function ?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z
	.p2align	4
"?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z": # @"?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z"
.seh_proc "?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$168, %rsp
	.seh_stackalloc 168
	.seh_endprologue
	movl	%r9d, 52(%rsp)
	movq	%r8, 88(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	152(%rsp), %rsi
	leaq	136(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_group_d@@YAXPEBMPEAM1H@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$168, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z" # -- Begin function ?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z
	.p2align	4
"?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z": # @"?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
.seh_proc "?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$184, %rsp
	.seh_stackalloc 184
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	240(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	248(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	256(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	168(%rsp), %rsi
	leaq	152(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$184, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z" # -- Begin function ?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z
	.p2align	4
"?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z": # @"?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
.seh_proc "?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$216, %rsp
	.seh_stackalloc 216
	.seh_endprologue
	movl	%r9d, 60(%rsp)
	movl	%r8d, 56(%rsp)
	movq	%rdx, 88(%rsp)
	movq	%rcx, 80(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	272(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	280(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	288(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	296(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	304(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	312(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	200(%rsp), %rsi
	leaq	184(%rsp), %rdi
	leaq	72(%rsp), %r8
	leaq	64(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	72(%rsp), %rax
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$216, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z" # -- Begin function ?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z
	.p2align	4
"?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z": # @"?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
.seh_proc "?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$232, %rsp
	.seh_stackalloc 232
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	288(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	296(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	304(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	312(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	320(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	328(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	336(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	344(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	352(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	216(%rsp), %rsi
	leaq	200(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$232, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_step;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_step                 # -- Begin function snor_blapo_step
	.p2align	4
snor_blapo_step:                        # @snor_blapo_step
.seh_proc snor_blapo_step
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r13
	.seh_pushreg %r13
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbp
	.seh_pushreg %rbp
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$424, %rsp                      # imm = 0x1A8
	.seh_stackalloc 424
	.seh_endprologue
	movq	%r9, 104(%rsp)                  # 8-byte Spill
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	cmpl	$0, 600(%rsp)
	je	.LBB13_1
# %bb.2:
	movq	568(%rsp), %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_4
	jmp	.LBB13_8
.LBB13_1:
	movq	$0, 112(%rsp)                   # 8-byte Folded Spill
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_8
.LBB13_4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB13_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB13_8:
	movl	584(%rsp), %ebp
	movq	528(%rsp), %rdi
	movabsq	$4294967360, %rsi               # imm = 0x100000040
	movq	%rsi, 412(%rsp)
	movl	$1, 420(%rsp)
	movabsq	$4294967297, %r13               # imm = 0x100000001
	movq	%r13, 400(%rsp)
	movl	$1, 408(%rsp)
	leaq	400(%rsp), %rcx
	leaq	412(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB13_9
# %bb.10:
	movl	576(%rsp), %ebx
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_11
	jmp	.LBB13_15
.LBB13_9:
	movl	%ebp, 48(%rsp)
	movq	%rdi, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	168(%rsp), %r14
	leaq	152(%rsp), %r15
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	movl	576(%rsp), %ebx
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_15
.LBB13_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB13_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB13_15:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 388(%rsp)
	movl	$1, 396(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%ebx, %ecx
	cmovgel	%ebx, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 376(%rsp)
	movq	%r13, 380(%rsp)
	leaq	376(%rsp), %rcx
	leaq	388(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB13_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_18
	jmp	.LBB13_22
.LBB13_16:
	movl	%ebp, 80(%rsp)
	movq	%rdi, 72(%rsp)
	movl	%ebx, 96(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 64(%rsp)
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	168(%rsp), %r14
	leaq	152(%rsp), %r15
	leaq	48(%rsp), %r8
	leaq	88(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	48(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_22
.LBB13_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_22
# %bb.19:
	movq	g_blapo_ev+32(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_22
# %bb.20:
	cmpl	$2, g_blapo_profile_nk(%rip)
	jg	.LBB13_22
# %bb.21:
	movl	$3, g_blapo_profile_nk(%rip)
.LBB13_22:
	movq	544(%rsp), %r12
	movq	%rsi, 364(%rsp)
	movl	$1, 372(%rsp)
	movq	%r13, 352(%rsp)
	movl	$1, 360(%rsp)
	leaq	352(%rsp), %rcx
	leaq	364(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB13_23
# %bb.24:
	movl	592(%rsp), %edi
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_25
	jmp	.LBB13_29
.LBB13_23:
	movq	536(%rsp), %rax
	movl	%ebp, 96(%rsp)
	movq	%r12, 72(%rsp)
	movq	104(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, 64(%rsp)
	movq	%rax, 56(%rsp)
	movq	%rdi, 48(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	168(%rsp), %r14
	leaq	152(%rsp), %r15
	leaq	88(%rsp), %r8
	leaq	80(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	88(%rsp), %rax
	movq	80(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	movl	592(%rsp), %edi
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_29
.LBB13_25:
	movq	g_blapo_ev+40(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_29
# %bb.26:
	movq	g_blapo_ev+48(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_29
# %bb.27:
	cmpl	$3, g_blapo_profile_nk(%rip)
	jg	.LBB13_29
# %bb.28:
	movl	$4, g_blapo_profile_nk(%rip)
.LBB13_29:
	movq	560(%rsp), %rbx
	movq	552(%rsp), %rbp
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 340(%rsp)
	movl	$1, 348(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%edi, %ecx
	cmovgel	%edi, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 328(%rsp)
	movq	%r13, 332(%rsp)
	leaq	328(%rsp), %rcx
	leaq	340(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB13_30
# %bb.31:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_32
	jmp	.LBB13_36
.LBB13_30:
	movl	%edi, 188(%rsp)
	movl	600(%rsp), %eax
	movl	%eax, 184(%rsp)
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 72(%rsp)
	movq	%rbx, 64(%rsp)
	movq	%rbp, 56(%rsp)
	movq	%r12, 48(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 88(%rsp)
	movl	576(%rsp), %eax
	movl	%eax, 180(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 80(%rsp)
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 96(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	180(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	184(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	188(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	168(%rsp), %r14
	leaq	152(%rsp), %r15
	leaq	144(%rsp), %r8
	leaq	136(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	144(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_36
.LBB13_32:
	movq	g_blapo_ev+56(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_36
# %bb.33:
	movq	g_blapo_ev+64(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_36
# %bb.34:
	cmpl	$4, g_blapo_profile_nk(%rip)
	jg	.LBB13_36
# %bb.35:
	movl	$5, g_blapo_profile_nk(%rip)
.LBB13_36:
	movq	%rsi, 316(%rsp)
	movl	$1, 324(%rsp)
	movq	%r13, 304(%rsp)
	movl	$1, 312(%rsp)
	leaq	304(%rsp), %rcx
	leaq	316(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB13_37
# %bb.38:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_39
	jmp	.LBB13_43
.LBB13_37:
	movl	584(%rsp), %eax
	movl	%eax, 80(%rsp)
	movq	%rbx, 72(%rsp)
	movq	%rbp, 64(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	168(%rsp), %r14
	leaq	152(%rsp), %r15
	leaq	48(%rsp), %r8
	leaq	88(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	48(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_group_d@@YAXPEBMPEAM1H@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_43
.LBB13_39:
	movq	g_blapo_ev+72(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_43
# %bb.40:
	movq	g_blapo_ev+80(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_43
# %bb.41:
	cmpl	$5, g_blapo_profile_nk(%rip)
	jg	.LBB13_43
# %bb.42:
	movl	$6, g_blapo_profile_nk(%rip)
.LBB13_43:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 292(%rsp)
	movl	$1, 300(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%edi, %ecx
	cmovgel	%edi, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 280(%rsp)
	movq	%r13, 284(%rsp)
	leaq	280(%rsp), %rcx
	leaq	292(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	movl	576(%rsp), %ecx
	je	.LBB13_44
# %bb.45:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB13_46
	jmp	.LBB13_48
.LBB13_44:
	movl	%edi, 96(%rsp)
	movl	600(%rsp), %eax
	movl	%eax, 144(%rsp)
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 72(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 64(%rsp)
	movl	%ecx, 136(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 56(%rsp)
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 48(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	136(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	168(%rsp), %rsi
	leaq	152(%rsp), %rdi
	leaq	88(%rsp), %r8
	leaq	80(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	88(%rsp), %rax
	movq	80(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"(%rip), %rcx
	leaq	192(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB13_48
.LBB13_46:
	movq	g_blapo_ev+88(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB13_48
# %bb.47:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB13_48:
	nop
	.seh_startepilogue
	addq	$424, %rsp                      # imm = 0x1A8
	popq	%rbx
	popq	%rbp
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_step_s;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_step_s               # -- Begin function snor_blapo_step_s
	.p2align	4
snor_blapo_step_s:                      # @snor_blapo_step_s
.seh_proc snor_blapo_step_s
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r13
	.seh_pushreg %r13
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbp
	.seh_pushreg %rbp
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$360, %rsp                      # imm = 0x168
	.seh_stackalloc 360
	.seh_endprologue
	movq	%r9, %rbx
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movl	576(%rsp), %r15d
	testl	%r15d, %r15d
	je	.LBB14_1
# %bb.2:
	movq	528(%rsp), %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movl	552(%rsp), %r12d
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB14_4
	jmp	.LBB14_8
.LBB14_1:
	movq	$0, 168(%rsp)                   # 8-byte Folded Spill
	movl	552(%rsp), %r12d
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB14_8
.LBB14_4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB14_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB14_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB14_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB14_8:
	movabsq	$4294967552, %rbp               # imm = 0x100000100
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movq	%rbp, 212(%rsp)
	cmpl	%r12d, %ecx
	cmovgel	%r12d, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 220(%rsp)
	movl	%eax, 200(%rsp)
	movabsq	$4294967297, %r13               # imm = 0x100000001
	movq	%r13, 204(%rsp)
	leaq	200(%rsp), %rcx
	leaq	212(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB14_9
# %bb.10:
	movl	568(%rsp), %r14d
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB14_11
	jmp	.LBB14_15
.LBB14_9:
	movl	560(%rsp), %eax
	movq	544(%rsp), %rcx
	movq	536(%rsp), %rdx
	movq	472(%rsp), %r8
	movq	464(%rsp), %r9
	movq	%rdx, 144(%rsp)
	movq	%rcx, 136(%rsp)
	movq	480(%rsp), %rcx
	movq	%rcx, 128(%rsp)
	movq	%r8, 120(%rsp)
	movq	%r9, 112(%rsp)
	movq	%rbx, 104(%rsp)
	movl	%eax, 64(%rsp)
	movl	%r12d, 56(%rsp)
	movq	%rdi, 96(%rsp)
	movq	%rsi, 88(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 272(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 280(%rsp)
	leaq	136(%rsp), %rax
	movq	%rax, 288(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 296(%rsp)
	leaq	344(%rsp), %r14
	leaq	328(%rsp), %r15
	leaq	80(%rsp), %r8
	leaq	72(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	80(%rsp), %rax
	movq	72(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	movl	576(%rsp), %r15d
	callq	hipLaunchKernel
	movl	568(%rsp), %r14d
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB14_15
.LBB14_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB14_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB14_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB14_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB14_15:
	movq	%rbp, 188(%rsp)
	movl	$1, 196(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%r14d, %ecx
	cmovgel	%r14d, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 176(%rsp)
	movq	%r13, 180(%rsp)
	leaq	176(%rsp), %rcx
	leaq	188(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB14_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB14_18
	jmp	.LBB14_20
.LBB14_16:
	movq	520(%rsp), %rax
	movq	512(%rsp), %rcx
	movq	504(%rsp), %rdx
	movq	496(%rsp), %r8
	movq	488(%rsp), %r9
	movl	%r14d, 164(%rsp)
	movl	%r15d, 160(%rsp)
	movq	168(%rsp), %r10                 # 8-byte Reload
	movq	%r10, 144(%rsp)
	movq	%rax, 136(%rsp)
	movq	%rcx, 128(%rsp)
	movq	%rdx, 120(%rsp)
	movq	%r8, 112(%rsp)
	movq	%r9, 104(%rsp)
	movq	480(%rsp), %rax
	movq	%rax, 96(%rsp)
	movq	%rbx, 88(%rsp)
	movl	%r12d, 156(%rsp)
	movq	%rdi, 80(%rsp)
	movq	%rsi, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	156(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 272(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 280(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 288(%rsp)
	leaq	136(%rsp), %rax
	movq	%rax, 296(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 304(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 312(%rsp)
	leaq	164(%rsp), %rax
	movq	%rax, 320(%rsp)
	leaq	344(%rsp), %rsi
	leaq	328(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB14_20
.LBB14_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB14_20
# %bb.19:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB14_20:
	nop
	.seh_startepilogue
	addq	$360, %rsp                      # imm = 0x168
	popq	%rbx
	popq	%rbp
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_ine_init;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_ine_init             # -- Begin function snor_blapo_ine_init
	.p2align	4
snor_blapo_ine_init:                    # @snor_blapo_ine_init
.seh_proc snor_blapo_ine_init
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r13
	.seh_pushreg %r13
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbp
	.seh_pushreg %rbp
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$264, %rsp                      # imm = 0x108
	.seh_stackalloc 264
	.seh_endprologue
	movq	%r9, %rsi
	movq	%r8, %r15
	movq	%rdx, %r14
	movq	%rcx, %rbx
	movl	392(%rsp), %r12d
	movl	384(%rsp), %edi
	movabsq	$4294967360, %r13               # imm = 0x100000040
	movq	%r13, 252(%rsp)
	movl	$1, 260(%rsp)
	movabsq	$4294967297, %rbp               # imm = 0x100000001
	movq	%rbp, 240(%rsp)
	movl	$1, 248(%rsp)
	leaq	240(%rsp), %rcx
	leaq	252(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB15_2
# %bb.1:
	movl	%r12d, 64(%rsp)
	movq	%rsi, 88(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	176(%rsp), %r13
	leaq	160(%rsp), %r12
	leaq	80(%rsp), %r8
	leaq	72(%rsp), %r9
	movq	%r13, %rcx
	movq	%r12, %rdx
	callq	__hipPopCallConfiguration
	movq	80(%rsp), %rax
	movq	72(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%r13, %rdx
	movabsq	$4294967360, %r13               # imm = 0x100000040
	movq	%r12, %r8
	movl	392(%rsp), %r12d
	callq	hipLaunchKernel
.LBB15_2:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 228(%rsp)
	movl	$1, 236(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%edi, %ecx
	cmovgel	%edi, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 216(%rsp)
	movq	%rbp, 220(%rsp)
	leaq	216(%rsp), %rcx
	leaq	228(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB15_4
# %bb.3:
	movl	%r12d, 96(%rsp)
	movq	%rsi, 88(%rsp)
	movl	%edi, 60(%rsp)
	movq	%r14, 80(%rsp)
	movq	%rbx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	176(%rsp), %rbx
	leaq	160(%rsp), %r14
	leaq	64(%rsp), %r8
	leaq	104(%rsp), %r9
	movq	%rbx, %rcx
	movq	%r14, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	104(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%rbx, %rdx
	movq	%r14, %r8
	callq	hipLaunchKernel
.LBB15_4:
	movq	%r13, 204(%rsp)
	movl	$1, 212(%rsp)
	movq	%rbp, 192(%rsp)
	movl	$1, 200(%rsp)
	leaq	192(%rsp), %rcx
	leaq	204(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB15_6
# %bb.5:
	movq	376(%rsp), %rax
	movq	368(%rsp), %rcx
	movl	%r12d, 60(%rsp)
	movq	%rax, 88(%rsp)
	movq	%r15, 80(%rsp)
	movq	%rcx, 72(%rsp)
	movq	%rsi, 64(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	176(%rsp), %rsi
	leaq	160(%rsp), %rdi
	leaq	104(%rsp), %r8
	leaq	96(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	104(%rsp), %rax
	movq	96(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
.LBB15_6:
	nop
	.seh_startepilogue
	addq	$264, %rsp                      # imm = 0x108
	popq	%rbx
	popq	%rbp
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z" # -- Begin function ?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z
	.p2align	4
"?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z": # @"?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
.seh_proc "?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$200, %rsp
	.seh_stackalloc 200
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	256(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	264(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	272(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	280(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	288(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	184(%rsp), %rsi
	leaq	168(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$200, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z" # -- Begin function ?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z
	.p2align	4
"?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z": # @"?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"
.seh_proc "?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$248, %rsp
	.seh_stackalloc 248
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movl	%r8d, 52(%rsp)
	movq	%rdx, 80(%rsp)
	movq	%rcx, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	304(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	312(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	320(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	328(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	336(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	344(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	352(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	360(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	368(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	376(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	384(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	232(%rsp), %rsi
	leaq	216(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$248, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z" # -- Begin function ?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z
	.p2align	4
"?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z": # @"?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
.seh_proc "?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$184, %rsp
	.seh_stackalloc 184
	.seh_endprologue
	movq	%r9, 88(%rsp)
	movq	%r8, 80(%rsp)
	movq	%rdx, 72(%rsp)
	movq	%rcx, 64(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	240(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	248(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	168(%rsp), %rsi
	leaq	152(%rsp), %rdi
	leaq	56(%rsp), %r8
	leaq	48(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	56(%rsp), %rax
	movq	48(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$184, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_step_ine;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_step_ine             # -- Begin function snor_blapo_step_ine
	.p2align	4
snor_blapo_step_ine:                    # @snor_blapo_step_ine
.seh_proc snor_blapo_step_ine
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r13
	.seh_pushreg %r13
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbp
	.seh_pushreg %rbp
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$360, %rsp                      # imm = 0x168
	.seh_stackalloc 360
	.seh_endprologue
	movq	%r9, %r12
	movq	%r8, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %r14
	movl	544(%rsp), %ebx
	testl	%ebx, %ebx
	je	.LBB19_1
# %bb.2:
	movq	504(%rsp), %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movl	528(%rsp), %r15d
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB19_4
	jmp	.LBB19_8
.LBB19_1:
	movq	$0, 120(%rsp)                   # 8-byte Folded Spill
	movl	528(%rsp), %r15d
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB19_8
.LBB19_4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB19_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB19_8:
	movabsq	$4294967552, %rbp               # imm = 0x100000100
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movq	%rbp, 348(%rsp)
	cmpl	%r15d, %ecx
	cmovgel	%r15d, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 356(%rsp)
	movl	%eax, 336(%rsp)
	movabsq	$4294967297, %r13               # imm = 0x100000001
	movq	%r13, 340(%rsp)
	leaq	336(%rsp), %rcx
	leaq	348(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB19_9
# %bb.10:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB19_11
	jmp	.LBB19_15
.LBB19_9:
	movl	528(%rsp), %eax
	movl	%eax, 100(%rsp)
	movl	%ebx, 96(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 88(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 80(%rsp)
	movq	488(%rsp), %rax
	movq	%rax, 72(%rsp)
	movq	472(%rsp), %rax
	movq	%rax, 64(%rsp)
	movq	%rdi, 56(%rsp)
	movl	512(%rsp), %eax
	movl	%eax, 140(%rsp)
	movq	%rsi, 48(%rsp)
	movq	%r14, 112(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	140(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	100(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	144(%rsp), %r15
	movq	%r13, %rbx
	movq	%rdi, %r13
	movq	%rbp, %rdi
	movq	%rsi, %rbp
	movq	%r14, %rsi
	leaq	248(%rsp), %r14
	leaq	104(%rsp), %r8
	leaq	128(%rsp), %r9
	movq	%r15, %rcx
	movq	%r14, %rdx
	callq	__hipPopCallConfiguration
	movq	104(%rsp), %rax
	movq	128(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	movq	%r15, %rdx
	movq	%r14, %r8
	movq	%rsi, %r14
	movq	%rbp, %rsi
	movq	%rdi, %rbp
	movq	%r13, %rdi
	movq	%rbx, %r13
	movl	544(%rsp), %ebx
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB19_15
.LBB19_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB19_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB19_15:
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 324(%rsp)
	movl	$1, 332(%rsp)
	movq	%r13, 312(%rsp)
	movl	$1, 320(%rsp)
	leaq	312(%rsp), %rcx
	leaq	324(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB19_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB19_18
	jmp	.LBB19_22
.LBB19_16:
	movl	520(%rsp), %eax
	movl	%eax, 48(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 88(%rsp)
	movq	488(%rsp), %rax
	movq	%rax, 80(%rsp)
	movq	%rdi, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	144(%rsp), %rcx
	movl	%ebx, %r15d
	movq	%r13, %rbx
	movq	%rdi, %r13
	movq	%rbp, %rdi
	movq	%rsi, %rbp
	movq	%r14, %rsi
	movq	%r12, %r14
	leaq	248(%rsp), %r12
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%r12, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_group_d@@YAXPEBMPEAM1H@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	leaq	144(%rsp), %rdx
	movq	%r12, %r8
	movq	%r14, %r12
	movq	%rsi, %r14
	movq	%rbp, %rsi
	movq	%rdi, %rbp
	movq	%r13, %rdi
	movq	%rbx, %r13
	movl	%r15d, %ebx
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB19_22
.LBB19_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_22
# %bb.19:
	movq	g_blapo_ev+32(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_22
# %bb.20:
	cmpl	$2, g_blapo_profile_nk(%rip)
	jg	.LBB19_22
# %bb.21:
	movl	$3, g_blapo_profile_nk(%rip)
.LBB19_22:
	movq	%rbp, 300(%rsp)
	movl	$1, 308(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movl	528(%rsp), %r15d
	cmpl	%r15d, %ecx
	cmovgel	%r15d, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 288(%rsp)
	movq	%r13, 292(%rsp)
	leaq	288(%rsp), %rcx
	leaq	300(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB19_23
# %bb.24:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB19_25
	jmp	.LBB19_29
.LBB19_23:
	movl	536(%rsp), %eax
	movl	%eax, 104(%rsp)
	movq	%r12, 88(%rsp)
	movl	%r15d, 128(%rsp)
	movl	%ebx, 100(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 80(%rsp)
	movq	%rdi, 72(%rsp)
	movl	512(%rsp), %eax
	movl	%eax, 96(%rsp)
	movq	%rsi, 64(%rsp)
	movq	%r14, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	100(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	144(%rsp), %rbx
	leaq	248(%rsp), %r14
	leaq	48(%rsp), %r8
	leaq	112(%rsp), %r9
	movq	%rbx, %rcx
	movq	%r14, %rdx
	callq	__hipPopCallConfiguration
	movq	48(%rsp), %rax
	movq	112(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	movq	%rbx, %rdx
	movq	%r14, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB19_29
.LBB19_25:
	movq	g_blapo_ev+40(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_29
# %bb.26:
	movq	g_blapo_ev+48(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_29
# %bb.27:
	cmpl	$3, g_blapo_profile_nk(%rip)
	jg	.LBB19_29
# %bb.28:
	movl	$4, g_blapo_profile_nk(%rip)
.LBB19_29:
	movq	%rbp, 276(%rsp)
	movl	$1, 284(%rsp)
	movl	520(%rsp), %eax
	movl	%eax, 264(%rsp)
	movq	%r13, 268(%rsp)
	leaq	264(%rsp), %rcx
	leaq	276(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB19_30
# %bb.31:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB19_32
	jmp	.LBB19_34
.LBB19_30:
	movq	480(%rsp), %rax
	movq	464(%rsp), %rcx
	movl	536(%rsp), %edx
	movl	%edx, 104(%rsp)
	movq	472(%rsp), %rdx
	movq	%rdx, 88(%rsp)
	movq	%rax, 80(%rsp)
	movq	%rdi, 72(%rsp)
	movq	%rcx, 64(%rsp)
	movq	%r12, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	144(%rsp), %rsi
	leaq	248(%rsp), %rdi
	leaq	48(%rsp), %r8
	leaq	112(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	48(%rsp), %rax
	movq	112(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB19_34
.LBB19_32:
	movq	g_blapo_ev+56(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB19_34
# %bb.33:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB19_34:
	nop
	.seh_startepilogue
	addq	$360, %rsp                      # imm = 0x168
	popq	%rbx
	popq	%rbp
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_step_s_ine;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_step_s_ine           # -- Begin function snor_blapo_step_s_ine
	.p2align	4
snor_blapo_step_s_ine:                  # @snor_blapo_step_s_ine
.seh_proc snor_blapo_step_s_ine
# %bb.0:
	pushq	%r15
	.seh_pushreg %r15
	pushq	%r14
	.seh_pushreg %r14
	pushq	%r13
	.seh_pushreg %r13
	pushq	%r12
	.seh_pushreg %r12
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	pushq	%rbp
	.seh_pushreg %rbp
	pushq	%rbx
	.seh_pushreg %rbx
	subq	$376, %rsp                      # imm = 0x178
	.seh_stackalloc 376
	.seh_endprologue
	movq	%r9, %rsi
	movq	%r8, %rdi
	movq	%rdx, %r14
	movq	%rcx, %rbx
	movl	568(%rsp), %ebp
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB20_5
# %bb.1:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_5
# %bb.2:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_5
# %bb.3:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB20_5
# %bb.4:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB20_5:
	movq	488(%rsp), %r15
	movabsq	$4294967552, %r12               # imm = 0x100000100
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movq	%r12, 212(%rsp)
	cmpl	%ebp, %ecx
	cmovgel	%ebp, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 220(%rsp)
	movl	%eax, 200(%rsp)
	movabsq	$4294967297, %r13               # imm = 0x100000001
	movq	%r13, 204(%rsp)
	leaq	200(%rsp), %rcx
	leaq	212(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB20_6
# %bb.7:
	movl	560(%rsp), %ebx
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB20_8
	jmp	.LBB20_12
.LBB20_6:
	movl	584(%rsp), %eax
	movq	528(%rsp), %r8
	movq	520(%rsp), %r9
	movq	512(%rsp), %r10
	movq	504(%rsp), %r11
	movq	%r15, %rdx
	xorl	%r15d, %r15d
	testl	%eax, %eax
	cmovneq	544(%rsp), %r15
	movq	%r13, %rcx
	movq	%r12, %r13
	movl	576(%rsp), %r12d
	movl	%r12d, 132(%rsp)
	movq	%r13, %r12
	movq	%rcx, %r13
	movq	%rsi, 112(%rsp)
	movl	%ebp, 128(%rsp)
	movl	%eax, 124(%rsp)
	movq	%r15, 104(%rsp)
	movq	%rdx, %r15
	movq	536(%rsp), %rax
	movq	%rax, 96(%rsp)
	movq	%r8, 88(%rsp)
	movq	%r9, 80(%rsp)
	movq	%r10, 72(%rsp)
	movq	%r11, 64(%rsp)
	movq	%rdx, 56(%rsp)
	movq	%rdi, 168(%rsp)
	movl	552(%rsp), %eax
	movl	%eax, 120(%rsp)
	movq	%r14, 160(%rsp)
	movq	%rbx, 152(%rsp)
	leaq	152(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 272(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 280(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 288(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 296(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 304(%rsp)
	leaq	124(%rsp), %rax
	movq	%rax, 312(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 320(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 328(%rsp)
	leaq	132(%rsp), %rax
	movq	%rax, 336(%rsp)
	leaq	360(%rsp), %rbx
	leaq	344(%rsp), %r14
	leaq	144(%rsp), %r8
	leaq	136(%rsp), %r9
	movq	%rbx, %rcx
	movq	%r14, %rdx
	callq	__hipPopCallConfiguration
	movq	144(%rsp), %rax
	movq	136(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%rbx, %rdx
	movq	%r14, %r8
	callq	hipLaunchKernel
	movl	560(%rsp), %ebx
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB20_12
.LBB20_8:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_12
# %bb.9:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_12
# %bb.10:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB20_12
# %bb.11:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB20_12:
	movq	%r12, 188(%rsp)
	movl	$1, 196(%rsp)
	movl	%ebx, 176(%rsp)
	movq	%r13, 180(%rsp)
	leaq	176(%rsp), %rcx
	leaq	188(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB20_13
# %bb.14:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB20_15
	jmp	.LBB20_17
.LBB20_13:
	movq	496(%rsp), %rax
	movq	480(%rsp), %rcx
	movl	576(%rsp), %edx
	movl	%edx, 56(%rsp)
	movq	%r15, 112(%rsp)
	movq	%rax, 104(%rsp)
	movq	%rdi, 96(%rsp)
	movq	%rcx, 88(%rsp)
	movq	%rsi, 80(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	360(%rsp), %rsi
	leaq	344(%rsp), %rdi
	leaq	72(%rsp), %r8
	leaq	64(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	72(%rsp), %rax
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB20_17
.LBB20_15:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_17
# %bb.16:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB20_17:
	nop
	.seh_startepilogue
	addq	$376, %rsp                      # imm = 0x178
	popq	%rbx
	popq	%rbp
	popq	%rdi
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ";
	.scl	2;
	.type	32;
	.endef
	.section	.text,"xr",discard,"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ"
	.globl	"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ" # -- Begin function ??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ
	.p2align	4
"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ": # @"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ"
# %bb.0:
	movq	$0, "?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A"(%rip)
	retq
                                        # -- End function
	.def	"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ";
	.scl	2;
	.type	32;
	.endef
	.section	.text,"xr",discard,"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ"
	.globl	"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ" # -- Begin function ??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ
	.p2align	4
"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ": # @"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ"
# %bb.0:
	movq	$0, "?id@?$numpunct@D@std@@2V0locale@2@A"(%rip)
	retq
                                        # -- End function
	.def	__hip_module_ctor;
	.scl	3;
	.type	32;
	.endef
	.text
	.p2align	4                               # -- Begin function __hip_module_ctor
__hip_module_ctor:                      # @__hip_module_ctor
.seh_proc __hip_module_ctor
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	subq	$96, %rsp
	.seh_stackalloc 96
	movaps	%xmm6, 80(%rsp)                 # 16-byte Spill
	.seh_savexmm %xmm6, 80
	.seh_endprologue
	movq	__hip_gpubin_handle_36328a15be7a058a(%rip), %rsi
	testq	%rsi, %rsi
	jne	.LBB23_2
# %bb.1:
	leaq	__hip_fatbin_wrapper(%rip), %rcx
	callq	__hipRegisterFatBinary
	movq	%rax, %rsi
	movq	%rax, __hip_gpubin_handle_36328a15be7a058a(%rip)
.LBB23_2:
	xorps	%xmm6, %xmm6
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_1(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_2(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_3(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_4(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_group_d@@YAXPEBMPEAM1H@Z"(%rip), %rdx
	leaq	.L__unnamed_5(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_6(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"(%rip), %rdx
	leaq	.L__unnamed_7(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_8(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_9(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"(%rip), %rdx
	leaq	.L__unnamed_10(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rdx
	leaq	.L__unnamed_11(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	leaq	__hip_module_dtor(%rip), %rcx
	movaps	80(%rsp), %xmm6                 # 16-byte Reload
	.seh_startepilogue
	addq	$96, %rsp
	popq	%rsi
	.seh_endepilogue
	jmp	atexit                          # TAILCALL
	.seh_endproc
                                        # -- End function
	.def	__hip_module_dtor;
	.scl	3;
	.type	32;
	.endef
	.p2align	4                               # -- Begin function __hip_module_dtor
__hip_module_dtor:                      # @__hip_module_dtor
.seh_proc __hip_module_dtor
# %bb.0:
	subq	$40, %rsp
	.seh_stackalloc 40
	.seh_endprologue
	movq	__hip_gpubin_handle_36328a15be7a058a(%rip), %rcx
	testq	%rcx, %rcx
	je	.LBB24_2
# %bb.1:
	callq	__hipUnregisterFatBinary
	movq	$0, __hip_gpubin_handle_36328a15be7a058a(%rip)
.LBB24_2:
	.seh_startepilogue
	addq	$40, %rsp
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.section	.bss,"bw",discard,_Avx2WmemEnabledWeakValue
	.globl	_Avx2WmemEnabledWeakValue       # @_Avx2WmemEnabledWeakValue
	.p2align	2, 0x0
_Avx2WmemEnabledWeakValue:
	.long	0                               # 0x0

	.lcomm	g_blapo_workers,4,4             # @g_blapo_workers
	.lcomm	g_blapo_events_ready,1          # @g_blapo_events_ready
	.lcomm	g_blapo_ev,112,16               # @g_blapo_ev
	.lcomm	g_blapo_profile,1               # @g_blapo_profile
	.lcomm	g_blapo_profile_nk,4,4          # @g_blapo_profile_nk
	.section	.rdata,"dr"
	.globl	"?blapo_rg_reset@@YAXPEAMH@Z"   # @"?blapo_rg_reset@@YAXPEAMH@Z"
	.p2align	3, 0x0
"?blapo_rg_reset@@YAXPEAMH@Z":
	.quad	"?__device_stub__blapo_rg_reset@@YAXPEAMH@Z"

	.globl	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z" # @"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
	.p2align	3, 0x0
"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z":
	.quad	"?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"

	.globl	"?blapo_rg_final@@YAXPEBM00PEAMH@Z" # @"?blapo_rg_final@@YAXPEBM00PEAMH@Z"
	.p2align	3, 0x0
"?blapo_rg_final@@YAXPEBM00PEAMH@Z":
	.quad	"?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z"

	.globl	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z" # @"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
	.p2align	3, 0x0
"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z":
	.quad	"?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"

	.globl	"?blapo_group_d@@YAXPEBMPEAM1H@Z" # @"?blapo_group_d@@YAXPEBMPEAM1H@Z"
	.p2align	3, 0x0
"?blapo_group_d@@YAXPEBMPEAM1H@Z":
	.quad	"?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z"

	.globl	"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z" # @"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
	.p2align	3, 0x0
"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z":
	.quad	"?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"

	.globl	"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z" # @"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
	.p2align	3, 0x0
"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z":
	.quad	"?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"

	.globl	"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z" # @"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
	.p2align	3, 0x0
"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z":
	.quad	"?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"

	.globl	"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z" # @"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
	.p2align	3, 0x0
"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z":
	.quad	"?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"

	.globl	"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z" # @"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"
	.p2align	3, 0x0
"?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z":
	.quad	"?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"

	.globl	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z" # @"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
	.p2align	3, 0x0
"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z":
	.quad	"?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z"

	.section	.bss,"bw",discard,"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A"
	.globl	"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A" # @"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A"
	.p2align	3, 0x0
"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A":
	.zero	8

	.section	.bss,"bw",discard,"?id@?$numpunct@D@std@@2V0locale@2@A"
	.globl	"?id@?$numpunct@D@std@@2V0locale@2@A" # @"?id@?$numpunct@D@std@@2V0locale@2@A"
	.p2align	3, 0x0
"?id@?$numpunct@D@std@@2V0locale@2@A":
	.zero	8

	.section	.rdata,"dr"
.L__unnamed_1:                          # @0
	.asciz	"_Z14blapo_rg_resetPfi"

.L__unnamed_2:                          # @1
	.asciz	"_Z13blapo_rg_tilePKxPKiiPfi"

.L__unnamed_3:                          # @2
	.asciz	"_Z14blapo_rg_finalPKfS0_S0_Pfi"

.L__unnamed_4:                          # @3
	.asciz	"_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii"

.L__unnamed_5:                          # @4
	.asciz	"_Z13blapo_group_dPKfPfS1_i"

.L__unnamed_6:                          # @5
	.asciz	"_Z12blapo_updatePKxPKiiPKfPvii"

.L__unnamed_7:                          # @6
	.asciz	"_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi"

.L__unnamed_8:                          # @7
	.asciz	"_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii"

.L__unnamed_9:                          # @8
	.asciz	"_Z16blapo_update_inePKxPKiiPKfPviiPfi"

.L__unnamed_10:                         # @9
	.asciz	"_Z17blapo_s_fused_inePKxPKiiPKfS4_PfS5_S5_S5_S2_PviiS5_i"

.L__unnamed_11:                         # @10
	.asciz	"_Z16blapo_ine_reducePfPKfS1_S_S_i"

	.section	.hipFatBinSegment,"dr"
	.p2align	3, 0x0                          # @__hip_fatbin_wrapper
__hip_fatbin_wrapper:
	.long	1212764230                      # 0x48495046
	.long	1                               # 0x1
	.quad	__hip_fatbin_36328a15be7a058a
	.quad	0

	.lcomm	__hip_gpubin_handle_36328a15be7a058a,8,8 # @__hip_gpubin_handle_36328a15be7a058a
	.section	.CRT$XCU,"dr",associative,"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A",unique,0
	.p2align	3, 0x0
	.quad	"??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ"
	.section	.CRT$XCU,"dr",associative,"?id@?$numpunct@D@std@@2V0locale@2@A",unique,0
	.p2align	3, 0x0
	.quad	"??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ"
	.section	.CRT$XCU,"dr",unique,0
	.p2align	3, 0x0
	.quad	__hip_module_ctor
	.bss
	.globl	__hip_cuid_36328a15be7a058a     # @__hip_cuid_36328a15be7a058a
__hip_cuid_36328a15be7a058a:
	.byte	0                               # 0x0

	.section	.drectve,"yni"
	.ascii	" /FAILIFMISMATCH:\"_CRT_STDIO_ISO_WIDE_SPECIFIERS=0\""
	.ascii	" /alternatename:_Avx2WmemEnabled=_Avx2WmemEnabledWeakValue"
	.ascii	" /FAILIFMISMATCH:\"_MSC_VER=1900\""
	.ascii	" /FAILIFMISMATCH:\"_ITERATOR_DEBUG_LEVEL=0\""
	.ascii	" /FAILIFMISMATCH:\"RuntimeLibrary=MT_StaticRelease\""
	.ascii	" /DEFAULTLIB:libcpmt.lib"
	.ascii	" /FAILIFMISMATCH:\"annotate_string=0\""
	.ascii	" /FAILIFMISMATCH:\"annotate_vector=0\""
	.ascii	" /FAILIFMISMATCH:\"annotate_optional=0\""
	.ascii	" /EXPORT:snor_blapo_set_workers"
	.ascii	" /EXPORT:snor_blapo_set_profile"
	.ascii	" /EXPORT:snor_blapo_profile_get"
	.ascii	" /EXPORT:snor_blapo_version"
	.ascii	" /EXPORT:snor_blapo_abi_hash"
	.ascii	" /EXPORT:snor_blapo_step"
	.ascii	" /EXPORT:snor_blapo_step_s"
	.ascii	" /EXPORT:snor_blapo_ine_init"
	.ascii	" /EXPORT:snor_blapo_step_ine"
	.ascii	" /EXPORT:snor_blapo_step_s_ine"
	.ascii	" /INCLUDE:\"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A\""
	.ascii	" /INCLUDE:\"?id@?$numpunct@D@std@@2V0locale@2@A\""
	.addrsig
	.addrsig_sym "?__device_stub__blapo_rg_reset@@YAXPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z"
	.addrsig_sym "?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
	.addrsig_sym "?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"
	.addrsig_sym "?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
	.addrsig_sym "??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ"
	.addrsig_sym "??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ"
	.addrsig_sym __hip_module_ctor
	.addrsig_sym __hip_module_dtor
	.addrsig_sym g_blapo_ev
	.addrsig_sym "?blapo_rg_reset@@YAXPEAMH@Z"
	.addrsig_sym "?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
	.addrsig_sym "?blapo_rg_final@@YAXPEBM00PEAMH@Z"
	.addrsig_sym "?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
	.addrsig_sym "?blapo_group_d@@YAXPEBMPEAM1H@Z"
	.addrsig_sym "?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
	.addrsig_sym "?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
	.addrsig_sym "?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
	.addrsig_sym "?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
	.addrsig_sym "?blapo_s_fused_ine@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3H@Z"
	.addrsig_sym "?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
	.addrsig_sym "?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A"
	.addrsig_sym "?id@?$numpunct@D@std@@2V0locale@2@A"
	.addrsig_sym __hip_fatbin_36328a15be7a058a
	.addrsig_sym __hip_fatbin_wrapper
	.addrsig_sym __hip_cuid_36328a15be7a058a
	.globl	_fltused

# __CLANG_OFFLOAD_BUNDLE____END__ host-x86_64-pc-windows-msvc-
