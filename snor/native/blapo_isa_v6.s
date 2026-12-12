
# __CLANG_OFFLOAD_BUNDLE____START__ hip-amdgcn-amd-amdhsa--gfx1100
	.amdgcn_target "amdgcn-amd-amdhsa--gfx1100"
	.amdhsa_code_object_version 6
	.text
	.protected	_Z14blapo_gf_resetv     ; -- Begin function _Z14blapo_gf_resetv
	.globl	_Z14blapo_gf_resetv
	.p2align	8
	.type	_Z14blapo_gf_resetv,@function
_Z14blapo_gf_resetv:                    ; @_Z14blapo_gf_resetv
; %bb.0:
	v_dual_mov_b32 v0, 0 :: v_dual_mov_b32 v1, 1
	s_getpc_b64 s[0:1]
	s_add_u32 s0, s0, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s1, s1, g_blapo_gfinite@rel32@hi+12
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z14blapo_gf_resetv
		.amdhsa_group_segment_fixed_size 0
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 0
		.amdhsa_user_sgpr_count 15
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 0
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
		.amdhsa_next_free_sgpr 2
		.amdhsa_reserve_vcc 0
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
	.size	_Z14blapo_gf_resetv, .Lfunc_end0-_Z14blapo_gf_resetv
                                        ; -- End function
	.set _Z14blapo_gf_resetv.num_vgpr, 2
	.set _Z14blapo_gf_resetv.num_agpr, 0
	.set _Z14blapo_gf_resetv.numbered_sgpr, 2
	.set _Z14blapo_gf_resetv.private_seg_size, 0
	.set _Z14blapo_gf_resetv.uses_vcc, 0
	.set _Z14blapo_gf_resetv.uses_flat_scratch, 0
	.set _Z14blapo_gf_resetv.has_dyn_sized_stack, 0
	.set _Z14blapo_gf_resetv.has_recursion, 0
	.set _Z14blapo_gf_resetv.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 40
; TotalNumSgprs: 2
; NumVgprs: 2
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 0 bytes/workgroup (compile time only)
; SGPRBlocks: 0
; VGPRBlocks: 0
; NumSGPRsForWavesPerEU: 2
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
	.protected	_Z13blapo_gf_scanPKxPKii ; -- Begin function _Z13blapo_gf_scanPKxPKii
	.globl	_Z13blapo_gf_scanPKxPKii
	.p2align	8
	.type	_Z13blapo_gf_scanPKxPKii,@function
_Z13blapo_gf_scanPKxPKii:               ; @_Z13blapo_gf_scanPKxPKii
; %bb.0:
	s_load_b32 s12, s[0:1], 0x10
	v_mov_b32_e32 v9, 0
	v_lshlrev_b32_e32 v1, 2, v0
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s12
	s_cbranch_scc1 .LBB1_27
; %bb.1:
	s_clause 0x1
	s_load_b128 s[4:7], s[0:1], 0x0
	s_load_b32 s13, s[0:1], 0x18
	v_dual_mov_b32 v4, 0 :: v_dual_lshlrev_b32 v3, 1, v0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v2, v4
	v_mov_b32_e32 v9, v4
	s_branch .LBB1_4
.LBB1_2:                                ;   in Loop: Header=BB1_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s1
.LBB1_3:                                ;   in Loop: Header=BB1_4 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s14
	s_add_i32 s15, s13, s15
	s_cmp_ge_i32 s15, s12
	s_cbranch_scc1 .LBB1_27
.LBB1_4:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_7 Depth 2
	s_mul_i32 s0, s15, 6
	s_mov_b32 s14, exec_lo
	s_ashr_i32 s1, s0, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[2:3], s[0:1], 2
	s_waitcnt lgkmcnt(0)
	s_add_u32 s2, s6, s2
	s_addc_u32 s3, s7, s3
	s_load_b64 s[2:3], s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	v_cmpx_gt_i32_e64 s2, v0
	s_cbranch_execz .LBB1_3
; %bb.5:                                ;   in Loop: Header=BB1_4 Depth=1
	s_lshl_b64 s[0:1], s[0:1], 3
	v_dual_mov_b32 v6, v2 :: v_dual_mov_b32 v5, v1
	s_add_u32 s0, s4, s0
	s_addc_u32 s1, s5, s1
	v_dual_mov_b32 v8, v4 :: v_dual_mov_b32 v7, v3
	s_load_b128 s[8:11], s[0:1], 0x0
	v_mov_b32_e32 v10, v0
	s_mov_b32 s1, 0
	s_branch .LBB1_7
.LBB1_6:                                ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_3) | instid1(VALU_DEP_4)
	v_and_b32_e32 v12, 0x7fffffff, v12
	v_cmp_class_f32_e64 s16, v11, 0x1f8
	v_add_f32_e32 v11, 1.0, v9
	v_add_co_u32 v7, s0, 0x200, v7
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v12
	v_add_co_ci_u32_e64 v8, null, 0, v8, s0
	v_add_co_u32 v5, s0, 0x400, v5
	s_and_b32 vcc_lo, s16, vcc_lo
	v_dual_cndmask_b32 v9, v11, v9 :: v_dual_add_nc_u32 v10, 0x100, v10
	v_add_co_ci_u32_e64 v6, null, 0, v6, s0
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_le_i32_e32 vcc_lo, s2, v10
	s_or_b32 s1, vcc_lo, s1
	s_and_not1_b32 exec_lo, exec_lo, s1
	s_cbranch_execz .LBB1_2
.LBB1_7:                                ;   Parent Loop BB1_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_mov_b32 s17, -1
	s_mov_b32 s0, 0
	s_cmp_lt_i32 s3, 1
	s_mov_b32 s16, 0
                                        ; implicit-def: $vgpr11
	s_cbranch_scc0 .LBB1_16
; %bb.8:                                ;   in Loop: Header=BB1_7 Depth=2
	s_and_b32 vcc_lo, exec_lo, s17
	s_cbranch_vccnz .LBB1_19
.LBB1_9:                                ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccz .LBB1_20
.LBB1_10:                               ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s0
	s_cbranch_vccnz .LBB1_12
.LBB1_11:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v11, vcc_lo, s10, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v12, null, s11, v6, vcc_lo
	flat_load_b32 v11, v[11:12]
.LBB1_12:                               ;   in Loop: Header=BB1_7 Depth=2
	s_mov_b32 s17, -1
	s_mov_b32 s0, 0
	s_cmp_lt_i32 s3, 1
	s_mov_b32 s16, 0
                                        ; implicit-def: $vgpr12
	s_cbranch_scc0 .LBB1_21
; %bb.13:                               ;   in Loop: Header=BB1_7 Depth=2
	s_and_b32 vcc_lo, exec_lo, s17
	s_cbranch_vccnz .LBB1_24
.LBB1_14:                               ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccz .LBB1_25
.LBB1_15:                               ;   in Loop: Header=BB1_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s0
	s_cbranch_vccnz .LBB1_6
	s_branch .LBB1_26
.LBB1_16:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_eq_u32 s3, 1
	s_mov_b32 s16, -1
                                        ; implicit-def: $vgpr11
	s_cbranch_scc0 .LBB1_18
; %bb.17:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v11, vcc_lo, s10, v7
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v12, null, s11, v8, vcc_lo
	s_mov_b32 s16, 0
	flat_load_u16 v11, v[11:12]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v11, 16, v11
.LBB1_18:                               ;   in Loop: Header=BB1_7 Depth=2
	s_branch .LBB1_9
.LBB1_19:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_lg_u32 s3, 0
	s_mov_b32 s0, -1
	s_cselect_b32 s16, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB1_10
.LBB1_20:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v11, vcc_lo, s10, v7
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v12, null, s11, v8, vcc_lo
	flat_load_u16 v11, v[11:12]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v11, v11
	s_cbranch_execz .LBB1_11
	s_branch .LBB1_12
.LBB1_21:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_eq_u32 s3, 1
	s_mov_b32 s16, -1
                                        ; implicit-def: $vgpr12
	s_cbranch_scc0 .LBB1_23
; %bb.22:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v12, vcc_lo, s8, v7
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v13, null, s9, v8, vcc_lo
	s_mov_b32 s16, 0
	flat_load_u16 v12, v[12:13]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v12, 16, v12
.LBB1_23:                               ;   in Loop: Header=BB1_7 Depth=2
	s_branch .LBB1_14
.LBB1_24:                               ;   in Loop: Header=BB1_7 Depth=2
	s_cmp_lg_u32 s3, 0
	s_mov_b32 s0, -1
	s_cselect_b32 s16, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB1_15
.LBB1_25:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v12, vcc_lo, s8, v7
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v13, null, s9, v8, vcc_lo
	flat_load_u16 v12, v[12:13]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v12, v12
	s_cbranch_execnz .LBB1_6
.LBB1_26:                               ;   in Loop: Header=BB1_7 Depth=2
	s_waitcnt lgkmcnt(0)
	v_add_co_u32 v12, vcc_lo, s8, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v13, null, s9, v6, vcc_lo
	flat_load_b32 v12, v[12:13]
	s_branch .LBB1_6
.LBB1_27:
	s_mov_b32 s0, exec_lo
	ds_store_b32 v1, v9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 0x80, v0
	s_cbranch_execz .LBB1_29
; %bb.28:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_29:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 64, v0
	s_cbranch_execz .LBB1_31
; %bb.30:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_31:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 32, v0
	s_cbranch_execz .LBB1_33
; %bb.32:
	ds_load_2addr_b32 v[2:3], v1 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_33:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 16, v0
	s_cbranch_execz .LBB1_35
; %bb.34:
	ds_load_2addr_b32 v[2:3], v1 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_35:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 8, v0
	s_cbranch_execz .LBB1_37
; %bb.36:
	ds_load_2addr_b32 v[2:3], v1 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_37:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 4, v0
	s_cbranch_execz .LBB1_39
; %bb.38:
	ds_load_2addr_b32 v[2:3], v1 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_39:
	s_or_b32 exec_lo, exec_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s0, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 2, v0
	s_cbranch_execz .LBB1_41
; %bb.40:
	ds_load_2addr_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB1_41:
	s_or_b32 exec_lo, exec_lo, s0
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s0, vcc_lo
	s_cbranch_execz .LBB1_43
; %bb.42:
	v_mov_b32_e32 v0, 0
	ds_load_b32 v0, v0 offset:4
	ds_load_b32 v2, v1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v0, v0, v2
	ds_store_b32 v1, v0
.LBB1_43:
	s_or_b32 exec_lo, exec_lo, s0
	v_mov_b32_e32 v0, 0
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v0, v0
	s_waitcnt lgkmcnt(0)
	v_cmp_lt_f32_e64 s0, 0.5, v0
	s_and_b32 s0, vcc_lo, s0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s1, s0
	s_cbranch_execz .LBB1_46
; %bb.44:
	v_mbcnt_lo_u32_b32 v0, exec_lo, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_and_b32 exec_lo, exec_lo, vcc_lo
	s_cbranch_execz .LBB1_46
; %bb.45:
	v_mov_b32_e32 v0, 0
	s_getpc_b64 s[0:1]
	s_add_u32 s0, s0, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s1, s1, g_blapo_gfinite@rel32@hi+12
	global_atomic_min_i32 v0, v0, s[0:1]
.LBB1_46:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z13blapo_gf_scanPKxPKii
		.amdhsa_group_segment_fixed_size 1024
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 280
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
		.amdhsa_next_free_vgpr 14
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
	.size	_Z13blapo_gf_scanPKxPKii, .Lfunc_end1-_Z13blapo_gf_scanPKxPKii
                                        ; -- End function
	.set _Z13blapo_gf_scanPKxPKii.num_vgpr, 14
	.set _Z13blapo_gf_scanPKxPKii.num_agpr, 0
	.set _Z13blapo_gf_scanPKxPKii.numbered_sgpr, 18
	.set _Z13blapo_gf_scanPKxPKii.private_seg_size, 0
	.set _Z13blapo_gf_scanPKxPKii.uses_vcc, 1
	.set _Z13blapo_gf_scanPKxPKii.uses_flat_scratch, 0
	.set _Z13blapo_gf_scanPKxPKii.has_dyn_sized_stack, 0
	.set _Z13blapo_gf_scanPKxPKii.has_recursion, 0
	.set _Z13blapo_gf_scanPKxPKii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 1348
; TotalNumSgprs: 20
; NumVgprs: 14
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 1024 bytes/workgroup (compile time only)
; SGPRBlocks: 2
; VGPRBlocks: 1
; NumSGPRsForWavesPerEU: 20
; NumVGPRsForWavesPerEU: 14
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
	s_cbranch_execz .LBB2_2
; %bb.1:
	s_load_b64 s[0:1], s[0:1], 0x0
	v_dual_mov_b32 v1, 0 :: v_dual_lshlrev_b32 v0, 2, v0
	s_waitcnt lgkmcnt(0)
	global_store_b32 v0, v1, s[0:1]
.LBB2_2:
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
.Lfunc_end2:
	.size	_Z14blapo_rg_resetPfi, .Lfunc_end2-_Z14blapo_rg_resetPfi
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
	s_cbranch_scc1 .LBB3_17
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
	s_branch .LBB3_4
.LBB3_2:                                ;   in Loop: Header=BB3_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s3
.LBB3_3:                                ;   in Loop: Header=BB3_4 Depth=1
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
	s_cbranch_scc1 .LBB3_17
.LBB3_4:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_7 Depth 2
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
	s_cbranch_execz .LBB3_3
; %bb.5:                                ;   in Loop: Header=BB3_4 Depth=1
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
	s_branch .LBB3_7
.LBB3_6:                                ;   in Loop: Header=BB3_7 Depth=2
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
	s_cbranch_execz .LBB3_2
.LBB3_7:                                ;   Parent Loop BB3_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_mov_b32 s16, -1
	s_mov_b32 s2, 0
	s_cmp_lt_i32 s9, 1
	s_mov_b32 s14, 0
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB3_11
; %bb.8:                                ;   in Loop: Header=BB3_7 Depth=2
	s_and_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB3_14
.LBB3_9:                                ;   in Loop: Header=BB3_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s14
	s_cbranch_vccz .LBB3_15
.LBB3_10:                               ;   in Loop: Header=BB3_7 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s2
	s_cbranch_vccnz .LBB3_6
	s_branch .LBB3_16
.LBB3_11:                               ;   in Loop: Header=BB3_7 Depth=2
	s_cmp_eq_u32 s9, 1
	s_mov_b32 s14, -1
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB3_13
; %bb.12:                               ;   in Loop: Header=BB3_7 Depth=2
	flat_load_u16 v17, v[9:10]
	s_mov_b32 s14, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v17, 16, v17
.LBB3_13:                               ;   in Loop: Header=BB3_7 Depth=2
	s_branch .LBB3_9
.LBB3_14:                               ;   in Loop: Header=BB3_7 Depth=2
	s_cmp_lg_u32 s9, 0
	s_mov_b32 s2, -1
	s_cselect_b32 s14, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s14
	s_cbranch_vccnz .LBB3_10
.LBB3_15:                               ;   in Loop: Header=BB3_7 Depth=2
	flat_load_u16 v17, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v17, v17
	s_cbranch_execnz .LBB3_6
.LBB3_16:                               ;   in Loop: Header=BB3_7 Depth=2
	flat_load_b32 v17, v[11:12]
	s_branch .LBB3_6
.LBB3_17:
	s_load_b32 s14, s[0:1], 0x20
	s_waitcnt lgkmcnt(0)
	s_cmp_lt_i32 s14, 1
	s_cbranch_scc1 .LBB3_40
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
	s_branch .LBB3_20
.LBB3_19:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s16
	s_add_i32 s10, s10, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s10, s14
	s_cbranch_scc1 .LBB3_40
.LBB3_20:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_39 Depth 2
	s_mov_b32 m0, s10
	s_lshl_b32 s15, s10, 10
	v_movrels_b32_e32 v10, v1
	v_lshl_add_u32 v9, v0, 2, s15
	ds_store_b32 v9, v10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB3_22
; %bb.21:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_22:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB3_24
; %bb.23:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_24:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB3_26
; %bb.25:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_26:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB3_28
; %bb.27:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_28:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB3_30
; %bb.29:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_30:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB3_32
; %bb.31:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_32:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB3_34
; %bb.33:                               ;   in Loop: Header=BB3_20 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB3_34:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB3_36
; %bb.35:                               ;   in Loop: Header=BB3_20 Depth=1
	v_mov_b32_e32 v10, s15
	ds_load_b32 v10, v10 offset:4
	ds_load_b32 v12, v9
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v12
	ds_store_b32 v9, v10
.LBB3_36:                               ;   in Loop: Header=BB3_20 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s16, s6
	s_cbranch_execz .LBB3_19
; %bb.37:                               ;   in Loop: Header=BB3_20 Depth=1
	s_mov_b32 s17, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v9, s17, 0
	v_cmp_eq_u32_e64 s7, 0, v9
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB3_19
; %bb.38:                               ;   in Loop: Header=BB3_20 Depth=1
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
.LBB3_39:                               ;   Parent Loop BB3_20 Depth=1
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
	s_cbranch_execnz .LBB3_39
	s_branch .LBB3_19
.LBB3_40:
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
.Lfunc_end3:
	.size	_Z13blapo_rg_tilePKxPKiiPfi, .Lfunc_end3-_Z13blapo_rg_tilePKxPKiiPfi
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
	s_cbranch_execz .LBB4_2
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
.LBB4_2:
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
.Lfunc_end4:
	.size	_Z14blapo_rg_finalPKfS0_S0_Pfi, .Lfunc_end4-_Z14blapo_rg_finalPKfS0_S0_Pfi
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
	.protected	_Z14blapo_rg_tiledPKxPKiS2_iPfi ; -- Begin function _Z14blapo_rg_tiledPKxPKiS2_iPfi
	.globl	_Z14blapo_rg_tiledPKxPKiS2_iPfi
	.p2align	8
	.type	_Z14blapo_rg_tiledPKxPKiS2_iPfi,@function
_Z14blapo_rg_tiledPKxPKiS2_iPfi:        ; @_Z14blapo_rg_tiledPKxPKiS2_iPfi
; %bb.0:
	s_load_b32 s3, s[0:1], 0x18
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
	s_cmp_ge_i32 s15, s3
	s_cbranch_scc1 .LBB5_19
; %bb.1:
	s_clause 0x2
	s_load_b128 s[4:7], s[0:1], 0x0
	s_load_b64 s[12:13], s[0:1], 0x10
	s_load_b32 s14, s[0:1], 0x30
	v_mov_b32_e32 v1, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v2, v1
	v_mov_b32_e32 v3, v1
	v_mov_b32_e32 v4, v1
	v_mov_b32_e32 v5, v1
	v_mov_b32_e32 v6, v1
	v_mov_b32_e32 v7, v1
	v_mov_b32_e32 v8, v1
	s_branch .LBB5_4
.LBB5_2:                                ;   in Loop: Header=BB5_4 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
.LBB5_3:                                ;   in Loop: Header=BB5_4 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s18
	s_mov_b32 m0, s11
	s_cmp_lt_u32 s11, 8
	v_movrels_b32_e32 v9, v1
	v_dual_mov_b32 v21, v8 :: v_dual_mov_b32 v20, v7
	v_dual_mov_b32 v15, v2 :: v_dual_mov_b32 v14, v1
	s_cselect_b32 vcc_lo, -1, 0
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_add_f32_e32 v9, v9, v13
	v_dual_mov_b32 v19, v6 :: v_dual_mov_b32 v18, v5
	v_dual_mov_b32 v17, v4 :: v_dual_mov_b32 v16, v3
	v_movreld_b32_e32 v14, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_dual_cndmask_b32 v1, v1, v14 :: v_dual_cndmask_b32 v4, v4, v17
	v_dual_cndmask_b32 v2, v2, v15 :: v_dual_cndmask_b32 v3, v3, v16
	v_dual_cndmask_b32 v6, v6, v19 :: v_dual_cndmask_b32 v5, v5, v18
	v_dual_cndmask_b32 v8, v8, v21 :: v_dual_cndmask_b32 v7, v7, v20
	s_add_i32 s15, s14, s15
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s15, s3
	s_cbranch_scc1 .LBB5_19
.LBB5_4:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_8 Depth 2
	s_lshl_b32 s8, s15, 2
	v_mov_b32_e32 v13, 0
	s_ashr_i32 s9, s8, 31
	s_mov_b32 s18, exec_lo
	s_lshl_b64 s[8:9], s[8:9], 2
	s_waitcnt lgkmcnt(0)
	s_add_u32 s8, s12, s8
	s_addc_u32 s9, s13, s9
	s_load_b128 s[8:11], s[8:9], 0x0
	s_waitcnt lgkmcnt(0)
	v_cmpx_gt_i32_e64 s10, v0
	s_cbranch_execz .LBB5_3
; %bb.5:                                ;   in Loop: Header=BB5_4 Depth=1
	s_mul_i32 s16, s8, 6
	v_add_nc_u32_e32 v9, s9, v0
	s_ashr_i32 s17, s16, 31
	v_mov_b32_e32 v13, 0
	s_lshl_b64 s[20:21], s[16:17], 2
	s_mov_b32 s8, 0
	s_add_u32 s20, s6, s20
	s_addc_u32 s21, s7, s21
	s_lshl_b64 s[16:17], s[16:17], 3
	v_ashrrev_i32_e32 v10, 31, v9
	s_add_u32 s16, s4, s16
	s_addc_u32 s17, s5, s17
	s_load_b64 s[22:23], s[16:17], 0x0
	s_load_b64 s[16:17], s[20:21], 0x0
	v_lshlrev_b64 v[11:12], 1, v[9:10]
	v_lshlrev_b64 v[14:15], 2, v[9:10]
	s_waitcnt lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v9, vcc_lo, s22, v11
	v_add_co_ci_u32_e64 v10, null, s23, v12, vcc_lo
	s_delay_alu instid0(VALU_DEP_3)
	v_add_co_u32 v11, vcc_lo, s22, v14
	v_mov_b32_e32 v14, v0
	v_add_co_ci_u32_e64 v12, null, s23, v15, vcc_lo
	s_branch .LBB5_8
.LBB5_6:                                ;   in Loop: Header=BB5_8 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_fmac_f32_e32 v13, v15, v15
.LBB5_7:                                ;   in Loop: Header=BB5_8 Depth=2
	s_or_b32 exec_lo, exec_lo, s2
	v_add_nc_u32_e32 v14, 0x100, v14
	v_add_co_u32 v9, vcc_lo, 0x200, v9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v10, null, 0, v10, vcc_lo
	v_cmp_le_i32_e32 vcc_lo, s10, v14
	v_add_co_u32 v11, s2, 0x400, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v12, null, 0, v12, s2
	s_or_b32 s8, vcc_lo, s8
	s_and_not1_b32 exec_lo, exec_lo, s8
	s_cbranch_execz .LBB5_2
.LBB5_8:                                ;   Parent Loop BB5_4 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v15, s9, v14
	s_mov_b32 s2, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s16, v15
	s_cbranch_execz .LBB5_7
; %bb.9:                                ;   in Loop: Header=BB5_8 Depth=2
	s_mov_b32 s21, -1
	s_mov_b32 s19, 0
	s_cmp_lt_i32 s17, 1
	s_mov_b32 s20, 0
                                        ; implicit-def: $vgpr15
	s_cbranch_scc0 .LBB5_13
; %bb.10:                               ;   in Loop: Header=BB5_8 Depth=2
	s_and_b32 vcc_lo, exec_lo, s21
	s_cbranch_vccnz .LBB5_16
.LBB5_11:                               ;   in Loop: Header=BB5_8 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s20
	s_cbranch_vccz .LBB5_17
.LBB5_12:                               ;   in Loop: Header=BB5_8 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s19
	s_cbranch_vccnz .LBB5_6
	s_branch .LBB5_18
.LBB5_13:                               ;   in Loop: Header=BB5_8 Depth=2
	s_cmp_eq_u32 s17, 1
	s_mov_b32 s20, -1
                                        ; implicit-def: $vgpr15
	s_cbranch_scc0 .LBB5_15
; %bb.14:                               ;   in Loop: Header=BB5_8 Depth=2
	flat_load_u16 v15, v[9:10]
	s_mov_b32 s20, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v15, 16, v15
.LBB5_15:                               ;   in Loop: Header=BB5_8 Depth=2
	s_branch .LBB5_11
.LBB5_16:                               ;   in Loop: Header=BB5_8 Depth=2
	s_cmp_lg_u32 s17, 0
	s_mov_b32 s19, -1
	s_cselect_b32 s20, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s20
	s_cbranch_vccnz .LBB5_12
.LBB5_17:                               ;   in Loop: Header=BB5_8 Depth=2
	flat_load_u16 v15, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v15, v15
	s_cbranch_execnz .LBB5_6
.LBB5_18:                               ;   in Loop: Header=BB5_8 Depth=2
	flat_load_b32 v15, v[11:12]
	s_branch .LBB5_6
.LBB5_19:
	s_load_b32 s14, s[0:1], 0x28
	s_waitcnt lgkmcnt(0)
	s_cmp_lt_i32 s14, 1
	s_cbranch_scc1 .LBB5_42
; %bb.20:
	s_load_b64 s[8:9], s[0:1], 0x20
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
	s_branch .LBB5_22
.LBB5_21:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s15
	s_add_i32 s10, s10, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s10, s14
	s_cbranch_scc1 .LBB5_42
.LBB5_22:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_41 Depth 2
	s_mov_b32 m0, s10
	s_lshl_b32 s7, s10, 10
	v_movrels_b32_e32 v10, v1
	v_lshl_add_u32 v9, v0, 2, s7
	ds_store_b32 v9, v10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, vcc_lo
	s_cbranch_execz .LBB5_24
; %bb.23:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_24:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s0
	s_cbranch_execz .LBB5_26
; %bb.25:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_26:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s1
	s_cbranch_execz .LBB5_28
; %bb.27:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_28:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB5_30
; %bb.29:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_30:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s3
	s_cbranch_execz .LBB5_32
; %bb.31:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_32:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s4
	s_cbranch_execz .LBB5_34
; %bb.33:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_34:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s5
	s_cbranch_execz .LBB5_36
; %bb.35:                               ;   in Loop: Header=BB5_22 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB5_36:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s6
	s_cbranch_execz .LBB5_38
; %bb.37:                               ;   in Loop: Header=BB5_22 Depth=1
	v_mov_b32_e32 v10, s7
	ds_load_b32 v10, v10 offset:4
	ds_load_b32 v12, v9
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v12
	ds_store_b32 v9, v10
.LBB5_38:                               ;   in Loop: Header=BB5_22 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_mov_b32_e32 v9, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v9, v9
	s_waitcnt lgkmcnt(0)
	v_cmp_neq_f32_e64 s7, 0, v9
	s_and_b32 s7, s6, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s15, s7
	s_cbranch_execz .LBB5_21
; %bb.39:                               ;   in Loop: Header=BB5_22 Depth=1
	s_mov_b32 s16, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v10, s16, 0
	v_cmp_eq_u32_e64 s7, 0, v10
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB5_21
; %bb.40:                               ;   in Loop: Header=BB5_22 Depth=1
	s_lshl_b64 s[12:13], s[10:11], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s12, s8, s12
	s_addc_u32 s13, s9, s13
	s_bcnt1_i32_b32 s7, s16
	global_load_b32 v10, v11, s[12:13]
	v_cvt_f32_ubyte0_e32 v12, s7
	s_mov_b32 s16, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v12, v9, v12
.LBB5_41:                               ;   Parent Loop BB5_22 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v9, v10, v12
	global_atomic_cmpswap_b32 v9, v11, v[9:10], s[12:13] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v9, v10
	v_mov_b32_e32 v10, v9
	s_or_b32 s16, s7, s16
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s16
	s_cbranch_execnz .LBB5_41
	s_branch .LBB5_21
.LBB5_42:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z14blapo_rg_tiledPKxPKiS2_iPfi
		.amdhsa_group_segment_fixed_size 8192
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
		.amdhsa_next_free_vgpr 22
		.amdhsa_next_free_sgpr 24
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
		.amdhsa_inst_pref_size 12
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
	.size	_Z14blapo_rg_tiledPKxPKiS2_iPfi, .Lfunc_end5-_Z14blapo_rg_tiledPKxPKiS2_iPfi
                                        ; -- End function
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.num_vgpr, 22
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.num_agpr, 0
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.numbered_sgpr, 24
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.private_seg_size, 0
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.uses_vcc, 1
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.uses_flat_scratch, 0
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.has_dyn_sized_stack, 0
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.has_recursion, 0
	.set _Z14blapo_rg_tiledPKxPKiS2_iPfi.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 1472
; TotalNumSgprs: 26
; NumVgprs: 22
; ScratchSize: 0
; MemoryBound: 0
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 8192 bytes/workgroup (compile time only)
; SGPRBlocks: 3
; VGPRBlocks: 2
; NumSGPRsForWavesPerEU: 26
; NumVGPRsForWavesPerEU: 22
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
	.protected	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii ; -- Begin function _Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
	.globl	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
	.p2align	8
	.type	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii,@function
_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii: ; @_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
; %bb.0:
	s_getpc_b64 s[2:3]
	s_add_u32 s2, s2, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s3, s3, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s2, s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	s_cmp_eq_u32 s2, 0
	s_cbranch_scc1 .LBB6_136
; %bb.1:
	s_load_b64 s[24:25], s[0:1], 0x40
	s_mov_b32 s10, s15
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s25
	s_cbranch_scc1 .LBB6_136
; %bb.2:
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
	s_branch .LBB6_5
.LBB6_3:                                ;   in Loop: Header=BB6_5 Depth=1
	s_add_i32 s30, s10, s25
	v_mov_b32_e32 v1, s8
	s_ashr_i32 s31, s30, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[30:31], s[30:31], 1
	s_add_u32 s8, s28, s30
	s_addc_u32 s9, s29, s31
	global_store_d16_hi_b16 v33, v1, s[8:9]
.LBB6_4:                                ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s41
	s_add_i32 s10, s10, s33
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_cmp_lt_i32 s10, s25
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc0 .LBB6_136
.LBB6_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_7 Depth 2
                                        ;     Child Loop BB6_19 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s36
	s_mov_b32 s26, s27
	s_cbranch_vccnz .LBB6_9
; %bb.6:                                ;   in Loop: Header=BB6_5 Depth=1
	s_mov_b32 s8, 0
	s_mov_b32 s9, s37
.LBB6_7:                                ;   Parent Loop BB6_5 Depth=1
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
	s_cbranch_scc1 .LBB6_7
; %bb.8:                                ;   in Loop: Header=BB6_5 Depth=1
	s_mul_i32 s26, s8, 6
.LBB6_9:                                ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_15
; %bb.10:                               ;   in Loop: Header=BB6_5 Depth=1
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
; %bb.11:                               ;   in Loop: Header=BB6_5 Depth=1
	v_sub_f32_e32 v22, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v21, v22, v21
	v_max_f32_e32 v22, v40, v21
                                        ; implicit-def: $vgpr21
                                        ; implicit-def: $vgpr40
; %bb.12:                               ;   in Loop: Header=BB6_5 Depth=1
	s_and_not1_saveexec_b32 s8, s8
; %bb.13:                               ;   in Loop: Header=BB6_5 Depth=1
	v_add_f32_e32 v3, 1.0, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v3, v3, v21
	v_min_f32_e32 v22, v40, v3
; %bb.14:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v3, v22, v22
	v_maxmin_f32 v22, v3, v7, v4
	ds_store_b64 v33, v[22:23] offset:5120
.LBB6_15:                               ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_41
; %bb.16:                               ;   in Loop: Header=BB6_5 Depth=1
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
	s_branch .LBB6_19
.LBB6_17:                               ;   in Loop: Header=BB6_19 Depth=2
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
.LBB6_18:                               ;   in Loop: Header=BB6_19 Depth=2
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
	s_cbranch_execz .LBB6_40
.LBB6_19:                               ;   Parent Loop BB6_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v47, v7, v46
	s_mov_b32 s8, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s26, v47
	s_cbranch_execz .LBB6_18
; %bb.20:                               ;   in Loop: Header=BB6_19 Depth=2
	s_mov_b32 s44, -1
	s_mov_b32 s42, 0
	s_cmp_lt_i32 s41, 1
	s_mov_b32 s43, 0
                                        ; implicit-def: $vgpr47
	s_cbranch_scc0 .LBB6_29
; %bb.21:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s44
	s_cbranch_vccnz .LBB6_32
.LBB6_22:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccz .LBB6_33
.LBB6_23:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB6_25
.LBB6_24:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v21
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v22, vcc_lo
	flat_load_b32 v47, v[47:48]
.LBB6_25:                               ;   in Loop: Header=BB6_19 Depth=2
	s_mov_b32 s44, -1
	s_mov_b32 s42, 0
	s_cmp_lt_i32 s41, 1
	s_mov_b32 s43, 0
                                        ; implicit-def: $vgpr48
	s_cbranch_scc0 .LBB6_34
; %bb.26:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s44
	s_cbranch_vccnz .LBB6_37
.LBB6_27:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccz .LBB6_38
.LBB6_28:                               ;   in Loop: Header=BB6_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB6_17
	s_branch .LBB6_39
.LBB6_29:                               ;   in Loop: Header=BB6_19 Depth=2
	s_cmp_eq_u32 s41, 1
	s_mov_b32 s43, -1
                                        ; implicit-def: $vgpr47
	s_cbranch_scc0 .LBB6_31
; %bb.30:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v4, vcc_lo
	s_mov_b32 s43, 0
	flat_load_u16 v47, v[47:48]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v47, 16, v47
.LBB6_31:                               ;   in Loop: Header=BB6_19 Depth=2
	s_branch .LBB6_22
.LBB6_32:                               ;   in Loop: Header=BB6_19 Depth=2
	s_cmp_lg_u32 s41, 0
	s_mov_b32 s42, -1
	s_cselect_b32 s43, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB6_23
.LBB6_33:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v47, vcc_lo, v19, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v48, null, v20, v4, vcc_lo
	flat_load_u16 v47, v[47:48]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v47, v47
	s_cbranch_execz .LBB6_24
	s_branch .LBB6_25
.LBB6_34:                               ;   in Loop: Header=BB6_19 Depth=2
	s_cmp_eq_u32 s41, 1
	s_mov_b32 s43, -1
                                        ; implicit-def: $vgpr48
	s_cbranch_scc0 .LBB6_36
; %bb.35:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v4, vcc_lo
	s_mov_b32 s43, 0
	flat_load_u16 v48, v[48:49]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v48, 16, v48
.LBB6_36:                               ;   in Loop: Header=BB6_19 Depth=2
	s_branch .LBB6_27
.LBB6_37:                               ;   in Loop: Header=BB6_19 Depth=2
	s_cmp_lg_u32 s41, 0
	s_mov_b32 s42, -1
	s_cselect_b32 s43, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s43
	s_cbranch_vccnz .LBB6_28
.LBB6_38:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v3
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v4, vcc_lo
	flat_load_u16 v48, v[48:49]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v48, v48
	s_cbranch_execnz .LBB6_17
.LBB6_39:                               ;   in Loop: Header=BB6_19 Depth=2
	v_add_co_u32 v48, vcc_lo, v17, v21
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v49, null, v18, v22, vcc_lo
	flat_load_b32 v48, v[48:49]
	s_branch .LBB6_17
.LBB6_40:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB6_41:                               ;   in Loop: Header=BB6_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s9
	ds_store_b32 v29, v43
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB6_43
; %bb.42:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v29 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_43:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB6_45
; %bb.44:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v29 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_45:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB6_47
; %bb.46:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_47:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB6_49
; %bb.48:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_49:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB6_51
; %bb.50:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_51:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB6_53
; %bb.52:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_53:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB6_55
; %bb.54:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v29 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v29, v3
.LBB6_55:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB6_57
; %bb.56:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_b32 v3, v33 offset:4100
	ds_load_b32 v4, v29
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v29, v3
.LBB6_57:                               ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_59
; %bb.58:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v30 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_59:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB6_61
; %bb.60:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v30 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_61:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB6_63
; %bb.62:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_63:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB6_65
; %bb.64:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_65:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB6_67
; %bb.66:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_67:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB6_69
; %bb.68:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_69:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB6_71
; %bb.70:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v30 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v30, v3
.LBB6_71:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB6_73
; %bb.72:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_b32 v3, v33 offset:2052
	ds_load_b32 v4, v30
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v30, v3
.LBB6_73:                               ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_75
; %bb.74:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v28 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_75:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB6_77
; %bb.76:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v28 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_77:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB6_79
; %bb.78:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_79:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB6_81
; %bb.80:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_81:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB6_83
; %bb.82:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_83:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB6_85
; %bb.84:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_85:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB6_87
; %bb.86:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v28 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v28, v3
.LBB6_87:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB6_89
; %bb.88:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_b32 v3, v33 offset:4
	ds_load_b32 v4, v28
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v28, v3
.LBB6_89:                               ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_91
; %bb.90:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v31 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_91:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB6_93
; %bb.92:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v31 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_93:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB6_95
; %bb.94:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_95:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB6_97
; %bb.96:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_97:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB6_99
; %bb.98:                               ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_99:                               ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB6_101
; %bb.100:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_101:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB6_103
; %bb.102:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v31 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v31, v3
.LBB6_103:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB6_105
; %bb.104:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_b32 v3, v33 offset:3076
	ds_load_b32 v4, v31
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v31, v3
.LBB6_105:                              ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_107
; %bb.106:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v32 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_107:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB6_109
; %bb.108:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_stride64_b32 v[3:4], v32 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_109:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB6_111
; %bb.110:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_111:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB6_113
; %bb.112:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_113:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB6_115
; %bb.114:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_115:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB6_117
; %bb.116:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_117:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB6_119
; %bb.118:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_2addr_b32 v[3:4], v32 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v4, v3
	ds_store_b32 v32, v3
.LBB6_119:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB6_121
; %bb.120:                              ;   in Loop: Header=BB6_5 Depth=1
	ds_load_b32 v3, v33 offset:1028
	ds_load_b32 v4, v32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v3, v3, v4
	ds_store_b32 v32, v3
.LBB6_121:                              ;   in Loop: Header=BB6_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s41, s2
	s_cbranch_execz .LBB6_4
; %bb.122:                              ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_vccz .LBB6_124
; %bb.123:                              ;   in Loop: Header=BB6_5 Depth=1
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
.LBB6_124:                              ;   in Loop: Header=BB6_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB6_4
; %bb.125:                              ;   in Loop: Header=BB6_5 Depth=1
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
; %bb.126:                              ;   in Loop: Header=BB6_5 Depth=1
	v_bfe_u32 v10, v17, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v10, v17, v10, 0x7fff
; %bb.127:                              ;   in Loop: Header=BB6_5 Depth=1
	s_and_not1_saveexec_b32 s8, s8
; %bb.128:                              ;   in Loop: Header=BB6_5 Depth=1
	v_and_b32_e32 v10, 0xffff, v17
	v_or_b32_e32 v13, 0x10000, v17
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v10
	v_cndmask_b32_e32 v10, v13, v17, vcc_lo
; %bb.129:                              ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_execz .LBB6_131
; %bb.130:                              ;   in Loop: Header=BB6_5 Depth=1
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
.LBB6_131:                              ;   in Loop: Header=BB6_5 Depth=1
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
	s_cbranch_vccnz .LBB6_4
; %bb.132:                              ;   in Loop: Header=BB6_5 Depth=1
	s_and_b32 s8, s26, 0x7f800000
	s_mov_b32 s9, -1
	s_cmp_eq_u32 s8, 0x7f800000
                                        ; implicit-def: $sgpr8
	s_cbranch_scc1 .LBB6_134
; %bb.133:                              ;   in Loop: Header=BB6_5 Depth=1
	s_bfe_u32 s8, s26, 0x10010
	s_mov_b32 s9, 0
	s_add_i32 s8, s26, s8
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s8, 0x7fff
.LBB6_134:                              ;   in Loop: Header=BB6_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s9
	s_cbranch_vccnz .LBB6_3
; %bb.135:                              ;   in Loop: Header=BB6_5 Depth=1
	s_and_b32 s8, s26, 0xffff
	s_or_b32 s9, s26, 0x10000
	s_cmp_eq_u32 s8, 0
	s_cselect_b32 s8, s26, s9
	s_branch .LBB6_3
.LBB6_136:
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
		.amdhsa_inst_pref_size 46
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
	.size	_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii, .Lfunc_end6-_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii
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
; codeLenInByte = 5768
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
	s_getpc_b64 s[2:3]
	s_add_u32 s2, s2, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s3, s3, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s2, s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	s_cmp_eq_u32 s2, 0
	s_cbranch_scc1 .LBB7_3
; %bb.1:
	s_load_b32 s2, s[0:1], 0x18
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e32 vcc_lo, s2, v0
	s_and_saveexec_b32 s2, vcc_lo
	s_cbranch_execz .LBB7_3
; %bb.2:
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
.LBB7_3:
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
.Lfunc_end7:
	.size	_Z13blapo_group_dPKfPfS1_i, .Lfunc_end7-_Z13blapo_group_dPKfPfS1_i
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
; codeLenInByte = 176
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
	s_cbranch_scc1 .LBB8_90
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
	s_branch .LBB8_5
.LBB8_2:                                ;   in Loop: Header=BB8_5 Depth=1
	s_ashr_i32 s11, s10, 31
	v_mov_b32_e32 v1, s8
	s_lshl_b64 s[24:25], s[10:11], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s24, s18, s24
	s_addc_u32 s25, s19, s25
	global_store_d16_hi_b16 v12, v1, s[24:25]
.LBB8_3:                                ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
.LBB8_4:                                ;   in Loop: Header=BB8_5 Depth=1
	s_add_i32 s10, s10, s26
	s_waitcnt_vscnt null, 0x0
	s_cmp_ge_i32 s10, s21
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB8_90
.LBB8_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB8_7 Depth 2
                                        ;     Child Loop BB8_15 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s27
	s_mov_b32 s22, s23
	s_cbranch_vccnz .LBB8_9
; %bb.6:                                ;   in Loop: Header=BB8_5 Depth=1
	s_mov_b32 s8, 0
	s_mov_b32 s9, s28
.LBB8_7:                                ;   Parent Loop BB8_5 Depth=1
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
	s_cbranch_scc1 .LBB8_7
; %bb.8:                                ;   in Loop: Header=BB8_5 Depth=1
	s_mul_i32 s22, s8, 6
.LBB8_9:                                ;   in Loop: Header=BB8_5 Depth=1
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
	s_cbranch_execz .LBB8_11
; %bb.10:                               ;   in Loop: Header=BB8_5 Depth=1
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
.LBB8_11:                               ;   in Loop: Header=BB8_5 Depth=1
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
	s_cbranch_execz .LBB8_52
; %bb.12:                               ;   in Loop: Header=BB8_5 Depth=1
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
	s_branch .LBB8_15
.LBB8_13:                               ;   in Loop: Header=BB8_15 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_sub_f32_e32 v23, v24, v22
	v_dual_fmac_f32 v16, v22, v22 :: v_dual_fmac_f32 v17, v23, v23
.LBB8_14:                               ;   in Loop: Header=BB8_15 Depth=2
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
	s_cbranch_execz .LBB8_51
.LBB8_15:                               ;   Parent Loop BB8_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v22, v15, v21
	s_mov_b32 s9, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s22, v22
	s_cbranch_execz .LBB8_14
; %bb.16:                               ;   in Loop: Header=BB8_15 Depth=2
	s_mov_b32 s35, -1
	s_mov_b32 s25, 0
	s_cmp_lt_i32 s33, 1
	s_mov_b32 s34, 0
                                        ; implicit-def: $vgpr23
	s_cbranch_scc0 .LBB8_26
; %bb.17:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB8_29
.LBB8_18:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB8_30
.LBB8_19:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccnz .LBB8_21
.LBB8_20:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v10, vcc_lo
	flat_load_b32 v23, v[22:23]
.LBB8_21:                               ;   in Loop: Header=BB8_15 Depth=2
	s_mov_b32 s35, -1
	s_mov_b32 s25, 0
	s_cmp_lt_i32 s33, 1
	s_mov_b32 s34, 0
                                        ; implicit-def: $vgpr22
	s_cbranch_scc0 .LBB8_31
; %bb.22:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB8_34
.LBB8_23:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB8_35
.LBB8_24:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccz .LBB8_36
.LBB8_25:                               ;   in Loop: Header=BB8_15 Depth=2
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v24, v22
	s_and_not1_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccnz .LBB8_13
	s_branch .LBB8_37
.LBB8_26:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
                                        ; implicit-def: $vgpr23
	s_cbranch_scc0 .LBB8_28
; %bb.27:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_load_u16 v22, v[22:23]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v23, 16, v22
.LBB8_28:                               ;   in Loop: Header=BB8_15 Depth=2
	s_branch .LBB8_18
.LBB8_29:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB8_19
.LBB8_30:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v22, vcc_lo, v3, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v23, null, v4, v6, vcc_lo
	flat_load_u16 v22, v[22:23]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v23, v22
	s_cbranch_execz .LBB8_20
	s_branch .LBB8_21
.LBB8_31:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
                                        ; implicit-def: $vgpr22
	s_cbranch_scc0 .LBB8_33
; %bb.32:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_load_u16 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v22, 16, v22
.LBB8_33:                               ;   in Loop: Header=BB8_15 Depth=2
	s_branch .LBB8_23
.LBB8_34:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB8_24
.LBB8_35:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v6, vcc_lo
	flat_load_u16 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v22, v22
	s_cbranch_execnz .LBB8_25
.LBB8_36:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v24, vcc_lo, v1, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v25, null, v2, v10, vcc_lo
	flat_load_b32 v22, v[24:25]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v24, v22
	s_and_not1_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccnz .LBB8_13
.LBB8_37:                               ;   in Loop: Header=BB8_15 Depth=2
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
	s_cbranch_scc0 .LBB8_41
; %bb.38:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB8_48
.LBB8_39:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccz .LBB8_49
.LBB8_40:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s25
	s_cbranch_vccnz .LBB8_13
	s_branch .LBB8_50
.LBB8_41:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_eq_u32 s33, 1
	s_mov_b32 s34, -1
	s_cbranch_scc0 .LBB8_47
; %bb.42:                               ;   in Loop: Header=BB8_15 Depth=2
	v_and_b32_e32 v23, 0x7f800000, v24
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v23
                                        ; implicit-def: $vgpr23
	s_and_saveexec_b32 s34, vcc_lo
	s_xor_b32 s34, exec_lo, s34
; %bb.43:                               ;   in Loop: Header=BB8_15 Depth=2
	v_bfe_u32 v23, v24, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v23, v24, v23, 0x7fff
; %bb.44:                               ;   in Loop: Header=BB8_15 Depth=2
	s_and_not1_saveexec_b32 s34, s34
; %bb.45:                               ;   in Loop: Header=BB8_15 Depth=2
	v_and_b32_e32 v23, 0xffff, v24
	v_or_b32_e32 v25, 0x10000, v24
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v23
	v_cndmask_b32_e32 v23, v25, v24, vcc_lo
; %bb.46:                               ;   in Loop: Header=BB8_15 Depth=2
	s_or_b32 exec_lo, exec_lo, s34
	v_add_co_u32 v25, vcc_lo, v1, v5
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, v2, v6, vcc_lo
	s_mov_b32 s34, 0
	flat_store_d16_hi_b16 v[25:26], v23
.LBB8_47:                               ;   in Loop: Header=BB8_15 Depth=2
	s_branch .LBB8_39
.LBB8_48:                               ;   in Loop: Header=BB8_15 Depth=2
	s_cmp_lg_u32 s33, 0
	s_mov_b32 s25, -1
	s_cselect_b32 s34, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s34
	s_cbranch_vccnz .LBB8_40
.LBB8_49:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v25, vcc_lo, v1, v5
	v_cvt_f16_f32_e32 v23, v24
	v_add_co_ci_u32_e64 v26, null, v2, v6, vcc_lo
	flat_store_b16 v[25:26], v23
	s_cbranch_execnz .LBB8_13
.LBB8_50:                               ;   in Loop: Header=BB8_15 Depth=2
	v_add_co_u32 v25, vcc_lo, v1, v9
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, v2, v10, vcc_lo
	flat_store_b32 v[25:26], v24
	s_branch .LBB8_13
.LBB8_51:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s24
.LBB8_52:                               ;   in Loop: Header=BB8_5 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s11
	s_and_b32 s8, s20, s8
	s_and_b32 vcc_lo, exec_lo, s8
	s_cbranch_vccz .LBB8_4
; %bb.53:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_store_b32 v11, v17
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s0
	s_cbranch_execz .LBB8_55
; %bb.54:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v11 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_55:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB8_57
; %bb.56:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v11 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_57:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB8_59
; %bb.58:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_59:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB8_61
; %bb.60:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_61:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB8_63
; %bb.62:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_63:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB8_65
; %bb.64:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_65:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB8_67
; %bb.66:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[1:2], v11 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v11, v1
.LBB8_67:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB8_69
; %bb.68:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_b32 v1, v12 offset:4
	ds_load_b32 v2, v11
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v11, v1
.LBB8_69:                               ;   in Loop: Header=BB8_5 Depth=1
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
	s_cbranch_execz .LBB8_71
; %bb.70:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[2:3], v13 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_71:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s1
	s_cbranch_execz .LBB8_73
; %bb.72:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_stride64_b32 v[2:3], v13 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_73:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s3
	s_cbranch_execz .LBB8_75
; %bb.74:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_75:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s4
	s_cbranch_execz .LBB8_77
; %bb.76:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_77:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s5
	s_cbranch_execz .LBB8_79
; %bb.78:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_79:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s6
	s_cbranch_execz .LBB8_81
; %bb.80:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_81:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s7
	s_cbranch_execz .LBB8_83
; %bb.82:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_2addr_b32 v[2:3], v13 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v13, v2
.LBB8_83:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s8, s2
	s_cbranch_execz .LBB8_85
; %bb.84:                               ;   in Loop: Header=BB8_5 Depth=1
	ds_load_b32 v2, v12 offset:1028
	ds_load_b32 v3, v13
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v2, v3
	ds_store_b32 v13, v2
.LBB8_85:                               ;   in Loop: Header=BB8_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s8
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB8_3
; %bb.86:                               ;   in Loop: Header=BB8_5 Depth=1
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
	s_cbranch_vccnz .LBB8_88
; %bb.87:                               ;   in Loop: Header=BB8_5 Depth=1
	s_bfe_u32 s8, s11, 0x10010
	s_mov_b32 s22, 0
	s_add_i32 s8, s11, s8
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s8, 0x7fff
.LBB8_88:                               ;   in Loop: Header=BB8_5 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s22
	s_cbranch_vccnz .LBB8_2
; %bb.89:                               ;   in Loop: Header=BB8_5 Depth=1
	s_and_b32 s8, s11, 0xffff
	s_or_b32 s22, s11, 0x10000
	s_cmp_eq_u32 s8, 0
	s_cselect_b32 s8, s11, s22
	s_branch .LBB8_2
.LBB8_90:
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
.Lfunc_end8:
	.size	_Z12blapo_updatePKxPKiiPKfPvii, .Lfunc_end8-_Z12blapo_updatePKxPKiiPKfPvii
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
	s_cbranch_scc1 .LBB9_19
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
	s_branch .LBB9_5
.LBB9_2:                                ;   in Loop: Header=BB9_5 Depth=1
	s_or_b32 exec_lo, exec_lo, s3
.LBB9_3:                                ;   in Loop: Header=BB9_5 Depth=1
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
.LBB9_4:                                ;   in Loop: Header=BB9_5 Depth=1
	s_add_i32 s15, s12, s15
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s15, s10
	s_cbranch_scc1 .LBB9_20
.LBB9_5:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB9_9 Depth 2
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
	s_cbranch_vccnz .LBB9_4
; %bb.6:                                ;   in Loop: Header=BB9_5 Depth=1
	s_load_b64 s[8:9], s[8:9], 0x0
	v_mov_b32_e32 v15, 0
	s_mov_b32 s14, exec_lo
	s_waitcnt lgkmcnt(0)
	v_cmpx_gt_i32_e64 s8, v0
	s_cbranch_execz .LBB9_3
; %bb.7:                                ;   in Loop: Header=BB9_5 Depth=1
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
	s_branch .LBB9_9
.LBB9_8:                                ;   in Loop: Header=BB9_9 Depth=2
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
	s_cbranch_execz .LBB9_2
.LBB9_9:                                ;   Parent Loop BB9_5 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_mov_b32 s17, -1
	s_mov_b32 s2, 0
	s_cmp_lt_i32 s9, 1
	s_mov_b32 s16, 0
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB9_13
; %bb.10:                               ;   in Loop: Header=BB9_9 Depth=2
	s_and_b32 vcc_lo, exec_lo, s17
	s_cbranch_vccnz .LBB9_16
.LBB9_11:                               ;   in Loop: Header=BB9_9 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccz .LBB9_17
.LBB9_12:                               ;   in Loop: Header=BB9_9 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s2
	s_cbranch_vccnz .LBB9_8
	s_branch .LBB9_18
.LBB9_13:                               ;   in Loop: Header=BB9_9 Depth=2
	s_cmp_eq_u32 s9, 1
	s_mov_b32 s16, -1
                                        ; implicit-def: $vgpr17
	s_cbranch_scc0 .LBB9_15
; %bb.14:                               ;   in Loop: Header=BB9_9 Depth=2
	flat_load_u16 v17, v[9:10]
	s_mov_b32 s16, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v17, 16, v17
.LBB9_15:                               ;   in Loop: Header=BB9_9 Depth=2
	s_branch .LBB9_11
.LBB9_16:                               ;   in Loop: Header=BB9_9 Depth=2
	s_cmp_lg_u32 s9, 0
	s_mov_b32 s2, -1
	s_cselect_b32 s16, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s16
	s_cbranch_vccnz .LBB9_12
.LBB9_17:                               ;   in Loop: Header=BB9_9 Depth=2
	flat_load_u16 v17, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v17, v17
	s_cbranch_execnz .LBB9_8
.LBB9_18:                               ;   in Loop: Header=BB9_9 Depth=2
	flat_load_b32 v17, v[11:12]
	s_branch .LBB9_8
.LBB9_19:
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
.LBB9_20:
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
	s_cbranch_scc1 .LBB9_45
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
	s_branch .LBB9_24
.LBB9_22:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s36
.LBB9_23:                               ;   in Loop: Header=BB9_24 Depth=1
	s_add_i32 s24, s24, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_eq_u32 s24, s11
	s_cbranch_scc1 .LBB9_45
.LBB9_24:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB9_44 Depth 2
	s_lshl_b32 s9, s24, 3
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b64 s[28:29], s[26:27], s9
	s_bitcmp0_b32 s28, 0
	s_cbranch_scc1 .LBB9_23
; %bb.25:                               ;   in Loop: Header=BB9_24 Depth=1
	s_mov_b32 m0, s24
	s_lshl_b32 s35, s24, 10
	v_movrels_b32_e32 v10, v1
	v_lshl_add_u32 v9, v0, 2, s35
	ds_store_b32 v9, v10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB9_27
; %bb.26:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_27:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s3
	s_cbranch_execz .LBB9_29
; %bb.28:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_stride64_b32 v[12:13], v9 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_29:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s4
	s_cbranch_execz .LBB9_31
; %bb.30:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_31:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s5
	s_cbranch_execz .LBB9_33
; %bb.32:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_33:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s6
	s_cbranch_execz .LBB9_35
; %bb.34:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_35:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s7
	s_cbranch_execz .LBB9_37
; %bb.36:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_37:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s8
	s_cbranch_execz .LBB9_39
; %bb.38:                               ;   in Loop: Header=BB9_24 Depth=1
	ds_load_2addr_b32 v[12:13], v9 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v13, v12
	ds_store_b32 v9, v10
.LBB9_39:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, vcc_lo
	s_cbranch_execz .LBB9_41
; %bb.40:                               ;   in Loop: Header=BB9_24 Depth=1
	v_mov_b32_e32 v10, s35
	ds_load_b32 v10, v10 offset:4
	ds_load_b32 v12, v9
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v12
	ds_store_b32 v9, v10
.LBB9_41:                               ;   in Loop: Header=BB9_24 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s36, vcc_lo
	s_cbranch_execz .LBB9_22
; %bb.42:                               ;   in Loop: Header=BB9_24 Depth=1
	s_mov_b32 s37, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v9, s37, 0
	v_cmp_eq_u32_e64 s9, 0, v9
	s_and_b32 s9, exec_lo, s9
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s9
	s_cbranch_execz .LBB9_22
; %bb.43:                               ;   in Loop: Header=BB9_24 Depth=1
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
.LBB9_44:                               ;   Parent Loop BB9_24 Depth=1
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
	s_cbranch_execnz .LBB9_44
	s_branch .LBB9_22
.LBB9_45:
	s_and_not1_b32 vcc_lo, exec_lo, s23
	s_waitcnt lgkmcnt(0)
	buffer_gl1_inv
	buffer_gl0_inv
	s_cbranch_vccnz .LBB9_55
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
	s_branch .LBB9_49
.LBB9_47:                               ;   in Loop: Header=BB9_49 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
.LBB9_48:                               ;   in Loop: Header=BB9_49 Depth=1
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
	s_cbranch_scc1 .LBB9_55
.LBB9_49:                               ; =>This Inner Loop Header: Depth=1
	s_lshl_b32 s1, s8, 3
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b64 s[20:21], s[12:13], s1
	s_bitcmp0_b32 s20, 0
	s_cbranch_scc1 .LBB9_48
; %bb.50:                               ;   in Loop: Header=BB9_49 Depth=1
	s_and_saveexec_b32 s10, s0
	s_cbranch_execz .LBB9_47
; %bb.51:                               ;   in Loop: Header=BB9_49 Depth=1
	s_mov_b32 s20, exec_lo
	s_mov_b32 s1, exec_lo
	v_mbcnt_lo_u32_b32 v1, s20, 0
                                        ; implicit-def: $vgpr2
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_eq_u32_e32 0, v1
	s_cbranch_execz .LBB9_53
; %bb.52:                               ;   in Loop: Header=BB9_49 Depth=1
	s_bcnt1_i32_b32 s20, s20
	s_delay_alu instid0(SALU_CYCLE_1)
	v_mov_b32_e32 v2, s20
	s_waitcnt lgkmcnt(0)
	global_atomic_add_u32 v2, v0, v2, s[6:7] glc
.LBB9_53:                               ;   in Loop: Header=BB9_49 Depth=1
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
	s_cbranch_execz .LBB9_47
; %bb.54:                               ;   in Loop: Header=BB9_49 Depth=1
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
	s_branch .LBB9_47
.LBB9_55:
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
.Lfunc_end9:
	.size	_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi, .Lfunc_end9-_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi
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
	s_cbranch_scc1 .LBB10_123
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
	s_branch .LBB10_6
.LBB10_2:                               ;   in Loop: Header=BB10_6 Depth=1
	s_ashr_i32 s35, s34, 31
	v_mov_b32_e32 v1, s9
	s_lshl_b64 s[40:41], s[34:35], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s40, s26, s40
	s_addc_u32 s41, s27, s41
	global_store_d16_hi_b16 v26, v1, s[40:41]
.LBB10_3:                               ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
.LBB10_4:                               ;   in Loop: Header=BB10_6 Depth=1
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
.LBB10_5:                               ;   in Loop: Header=BB10_6 Depth=1
	s_add_i32 s34, s34, s33
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s34, s37
	s_cbranch_scc1 .LBB10_123
.LBB10_6:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB10_8 Depth 2
                                        ;     Child Loop BB10_23 Depth 2
                                        ;     Child Loop BB10_84 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s46
	s_mov_b32 s38, s39
	s_cbranch_vccnz .LBB10_10
; %bb.7:                                ;   in Loop: Header=BB10_6 Depth=1
	s_mov_b32 s9, 0
	s_mov_b32 s10, s47
.LBB10_8:                               ;   Parent Loop BB10_6 Depth=1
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
	s_cbranch_scc1 .LBB10_8
; %bb.9:                                ;   in Loop: Header=BB10_6 Depth=1
	s_mul_i32 s38, s9, 6
.LBB10_10:                              ;   in Loop: Header=BB10_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[38:39], 2
	s_add_u32 s10, s30, s10
	s_addc_u32 s11, s31, s11
	global_load_b96 v[19:21], v26, s[10:11]
	s_waitcnt vmcnt(0)
	v_cmp_lt_i32_e32 vcc_lo, 0x1000, v21
	v_readfirstlane_b32 s50, v19
	v_readfirstlane_b32 s51, v20
	s_cbranch_vccnz .LBB10_5
; %bb.11:                               ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_execz .LBB10_19
; %bb.12:                               ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_vccnz .LBB10_14
; %bb.13:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_14:                              ;   in Loop: Header=BB10_6 Depth=1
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
; %bb.15:                               ;   in Loop: Header=BB10_6 Depth=1
	v_sub_f32_e32 v23, 1.0, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v22, v23, v22
	v_max_f32_e32 v23, v41, v22
                                        ; implicit-def: $vgpr22
                                        ; implicit-def: $vgpr41
; %bb.16:                               ;   in Loop: Header=BB10_6 Depth=1
	s_and_not1_saveexec_b32 s9, s9
; %bb.17:                               ;   in Loop: Header=BB10_6 Depth=1
	v_add_f32_e32 v11, 1.0, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v11, v11, v22
	v_min_f32_e32 v23, v41, v11
; %bb.18:                               ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v11, v23, v23
	v_maxmin_f32 v11, v11, v15, v12
	ds_store_2addr_b32 v35, v11, v24 offset1:4
.LBB10_19:                              ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_execz .LBB10_45
; %bb.20:                               ;   in Loop: Header=BB10_6 Depth=1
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
	s_branch .LBB10_23
.LBB10_21:                              ;   in Loop: Header=BB10_23 Depth=2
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
.LBB10_22:                              ;   in Loop: Header=BB10_23 Depth=2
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
	s_cbranch_execz .LBB10_44
.LBB10_23:                              ;   Parent Loop BB10_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v49, v15, v48
	s_mov_b32 s10, exec_lo
	v_cmpx_gt_i32_e64 s50, v49
	s_cbranch_execz .LBB10_22
; %bb.24:                               ;   in Loop: Header=BB10_23 Depth=2
	s_mov_b32 s53, -1
	s_mov_b32 s38, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s52, 0
                                        ; implicit-def: $vgpr49
	s_cbranch_scc0 .LBB10_33
; %bb.25:                               ;   in Loop: Header=BB10_23 Depth=2
	s_and_b32 vcc_lo, exec_lo, s53
	s_cbranch_vccnz .LBB10_36
.LBB10_26:                              ;   in Loop: Header=BB10_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccz .LBB10_37
.LBB10_27:                              ;   in Loop: Header=BB10_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB10_29
.LBB10_28:                              ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v22
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v23, vcc_lo
	flat_load_b32 v49, v[49:50]
.LBB10_29:                              ;   in Loop: Header=BB10_23 Depth=2
	s_mov_b32 s53, -1
	s_mov_b32 s38, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s52, 0
                                        ; implicit-def: $vgpr50
	s_cbranch_scc0 .LBB10_38
; %bb.30:                               ;   in Loop: Header=BB10_23 Depth=2
	s_and_b32 vcc_lo, exec_lo, s53
	s_cbranch_vccnz .LBB10_41
.LBB10_31:                              ;   in Loop: Header=BB10_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccz .LBB10_42
.LBB10_32:                              ;   in Loop: Header=BB10_23 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB10_21
	s_branch .LBB10_43
.LBB10_33:                              ;   in Loop: Header=BB10_23 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s52, -1
                                        ; implicit-def: $vgpr49
	s_cbranch_scc0 .LBB10_35
; %bb.34:                               ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v12, vcc_lo
	s_mov_b32 s52, 0
	flat_load_u16 v49, v[49:50]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v49, 16, v49
.LBB10_35:                              ;   in Loop: Header=BB10_23 Depth=2
	s_branch .LBB10_26
.LBB10_36:                              ;   in Loop: Header=BB10_23 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s38, -1
	s_cselect_b32 s52, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccnz .LBB10_27
.LBB10_37:                              ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v49, vcc_lo, v3, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v50, null, v4, v12, vcc_lo
	flat_load_u16 v49, v[49:50]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v49, v49
	s_cbranch_execz .LBB10_28
	s_branch .LBB10_29
.LBB10_38:                              ;   in Loop: Header=BB10_23 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s52, -1
                                        ; implicit-def: $vgpr50
	s_cbranch_scc0 .LBB10_40
; %bb.39:                               ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v12, vcc_lo
	s_mov_b32 s52, 0
	flat_load_u16 v50, v[50:51]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v50, 16, v50
.LBB10_40:                              ;   in Loop: Header=BB10_23 Depth=2
	s_branch .LBB10_31
.LBB10_41:                              ;   in Loop: Header=BB10_23 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s38, -1
	s_cselect_b32 s52, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s52
	s_cbranch_vccnz .LBB10_32
.LBB10_42:                              ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v11
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v12, vcc_lo
	flat_load_u16 v50, v[50:51]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v50, v50
	s_cbranch_execnz .LBB10_21
.LBB10_43:                              ;   in Loop: Header=BB10_23 Depth=2
	v_add_co_u32 v50, vcc_lo, v1, v22
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v51, null, v2, v23, vcc_lo
	flat_load_b32 v50, v[50:51]
	s_branch .LBB10_21
.LBB10_44:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s35
.LBB10_45:                              ;   in Loop: Header=BB10_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s11
	ds_store_2addr_stride64_b32 v34, v31, v41 offset1:4
	ds_store_2addr_stride64_b32 v34, v42, v43 offset0:8 offset1:12
	ds_store_b32 v34, v44 offset:4096
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s0
	s_cbranch_execz .LBB10_47
; %bb.46:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_47:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s1
	s_cbranch_execz .LBB10_49
; %bb.48:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_49:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s3
	s_cbranch_execz .LBB10_51
; %bb.50:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_51:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB10_53
; %bb.52:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_53:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB10_55
; %bb.54:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_55:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB10_57
; %bb.56:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_57:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB10_59
; %bb.58:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_59:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB10_61
; %bb.60:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_61:                              ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_execz .LBB10_79
; %bb.62:                               ;   in Loop: Header=BB10_6 Depth=1
	global_load_b64 v[3:4], v26, s[44:45] offset:40
	ds_load_b32 v11, v26 offset:36864
	s_mov_b32 s10, -1
	s_waitcnt lgkmcnt(0)
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v11
	s_cbranch_vccz .LBB10_64
; %bb.63:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_64:                              ;   in Loop: Header=BB10_6 Depth=1
	v_mov_b32_e32 v11, 0
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccnz .LBB10_78
; %bb.65:                               ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_execz .LBB10_67
; %bb.66:                               ;   in Loop: Header=BB10_6 Depth=1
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
.LBB10_67:                              ;   in Loop: Header=BB10_6 Depth=1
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
; %bb.68:                               ;   in Loop: Header=BB10_6 Depth=1
	v_bfe_u32 v7, v13, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v7, v13, v7, 0x7fff
                                        ; implicit-def: $vgpr13
; %bb.69:                               ;   in Loop: Header=BB10_6 Depth=1
	s_and_not1_saveexec_b32 s11, s11
; %bb.70:                               ;   in Loop: Header=BB10_6 Depth=1
	v_and_b32_e32 v7, 0xffff, v13
	v_or_b32_e32 v8, 0x10000, v13
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v7
	v_cndmask_b32_e32 v7, v8, v13, vcc_lo
; %bb.71:                               ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	v_add_co_u32 v8, vcc_lo, v27, s44
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v9, null, s45, v28, vcc_lo
	s_and_not1_b32 vcc_lo, exec_lo, s36
	flat_store_d16_hi_b16 v[17:18], v7
	flat_store_b32 v[8:9], v24
	s_cbranch_vccnz .LBB10_77
; %bb.72:                               ;   in Loop: Header=BB10_6 Depth=1
	s_and_b32 s11, s10, 0x7f800000
	s_mov_b32 s35, -1
	s_cmp_eq_u32 s11, 0x7f800000
                                        ; implicit-def: $sgpr11
	s_cbranch_scc1 .LBB10_74
; %bb.73:                               ;   in Loop: Header=BB10_6 Depth=1
	s_bfe_u32 s11, s10, 0x10010
	s_mov_b32 s35, 0
	s_add_i32 s11, s10, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s11, 0x7fff
.LBB10_74:                              ;   in Loop: Header=BB10_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB10_76
; %bb.75:                               ;   in Loop: Header=BB10_6 Depth=1
	s_and_b32 s11, s10, 0xffff
	s_or_b32 s35, s10, 0x10000
	s_cmp_eq_u32 s11, 0
	s_cselect_b32 s11, s10, s35
.LBB10_76:                              ;   in Loop: Header=BB10_6 Depth=1
	s_add_i32 s42, s34, s37
	v_mov_b32_e32 v7, s11
	s_ashr_i32 s43, s42, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[42:43], s[42:43], 1
	s_add_u32 s10, s26, s42
	s_addc_u32 s11, s27, s43
	global_store_d16_hi_b16 v26, v7, s[10:11]
.LBB10_77:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_store_b32 v26, v6 offset:37892
	flat_load_b32 v11, v[3:4] offset:4
.LBB10_78:                              ;   in Loop: Header=BB10_6 Depth=1
	global_load_b32 v10, v26, s[40:41] offset:24
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b64 v26, v[10:11] offset:37896
.LBB10_79:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s38
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v6, v26 offset:37892
	v_dual_mov_b32 v10, 0 :: v_dual_mov_b32 v9, 0
	s_waitcnt lgkmcnt(0)
	v_cmp_nle_f32_e32 vcc_lo, 0, v6
	s_cbranch_vccnz .LBB10_101
; %bb.80:                               ;   in Loop: Header=BB10_6 Depth=1
	v_dual_mov_b32 v9, 0 :: v_dual_mov_b32 v10, 0
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB10_100
; %bb.81:                               ;   in Loop: Header=BB10_6 Depth=1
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
	s_branch .LBB10_84
.LBB10_82:                              ;   in Loop: Header=BB10_84 Depth=2
	v_sub_f32_e32 v7, v7, v8
	v_fma_f32 v8, v8, v8, v9
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v7, v7, v7, v10
	v_cndmask_b32_e64 v9, v8, v9, s8
	s_delay_alu instid0(VALU_DEP_2)
	v_cndmask_b32_e64 v10, v7, v10, s8
.LBB10_83:                              ;   in Loop: Header=BB10_84 Depth=2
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
	s_cbranch_execz .LBB10_99
.LBB10_84:                              ;   Parent Loop BB10_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v7, v15, v13
	s_mov_b32 s9, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s50, v7
	s_cbranch_execz .LBB10_83
; %bb.85:                               ;   in Loop: Header=BB10_84 Depth=2
	ds_load_2addr_stride64_b32 v[7:8], v12 offset1:64
	s_mov_b32 s42, -1
	s_mov_b32 s35, 0
	s_cmp_lt_i32 s51, 1
	s_mov_b32 s38, 0
	s_waitcnt lgkmcnt(0)
	v_dual_mul_f32 v14, v4, v7 :: v_dual_mul_f32 v7, v3, v8
	s_delay_alu instid0(VALU_DEP_1)
	v_fmac_f32_e32 v7, v11, v14
	s_cbranch_scc0 .LBB10_89
; %bb.86:                               ;   in Loop: Header=BB10_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB10_96
.LBB10_87:                              ;   in Loop: Header=BB10_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccz .LBB10_97
.LBB10_88:                              ;   in Loop: Header=BB10_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB10_82
	s_branch .LBB10_98
.LBB10_89:                              ;   in Loop: Header=BB10_84 Depth=2
	s_cmp_eq_u32 s51, 1
	s_mov_b32 s38, -1
	s_cbranch_scc0 .LBB10_95
; %bb.90:                               ;   in Loop: Header=BB10_84 Depth=2
	v_and_b32_e32 v14, 0x7f800000, v7
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v14
                                        ; implicit-def: $vgpr14
	s_and_saveexec_b32 s38, vcc_lo
	s_xor_b32 s38, exec_lo, s38
; %bb.91:                               ;   in Loop: Header=BB10_84 Depth=2
	v_bfe_u32 v14, v7, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v14, v7, v14, 0x7fff
; %bb.92:                               ;   in Loop: Header=BB10_84 Depth=2
	s_and_not1_saveexec_b32 s38, s38
; %bb.93:                               ;   in Loop: Header=BB10_84 Depth=2
	v_and_b32_e32 v14, 0xffff, v7
	v_or_b32_e32 v16, 0x10000, v7
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v14
	v_cndmask_b32_e32 v14, v16, v7, vcc_lo
; %bb.94:                               ;   in Loop: Header=BB10_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s38
	s_mov_b32 s38, 0
	flat_store_d16_hi_b16 v[5:6], v14
.LBB10_95:                              ;   in Loop: Header=BB10_84 Depth=2
	s_branch .LBB10_87
.LBB10_96:                              ;   in Loop: Header=BB10_84 Depth=2
	s_cmp_lg_u32 s51, 0
	s_mov_b32 s35, -1
	s_cselect_b32 s38, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s38
	s_cbranch_vccnz .LBB10_88
.LBB10_97:                              ;   in Loop: Header=BB10_84 Depth=2
	v_cvt_f16_f32_e32 v14, v7
	flat_store_b16 v[5:6], v14
	s_cbranch_execnz .LBB10_82
.LBB10_98:                              ;   in Loop: Header=BB10_84 Depth=2
	flat_store_b32 v[1:2], v7
	s_branch .LBB10_82
.LBB10_99:                              ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB10_100:                             ;   in Loop: Header=BB10_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s10
.LBB10_101:                             ;   in Loop: Header=BB10_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s36
	s_cbranch_vccnz .LBB10_4
; %bb.102:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_store_2addr_stride64_b32 v34, v10, v9 offset1:4
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s0
	s_cbranch_execz .LBB10_104
; %bb.103:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:2
	ds_load_b32 v3, v36 offset:512
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_104:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s1
	s_cbranch_execz .LBB10_106
; %bb.105:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:1
	ds_load_b32 v3, v36 offset:256
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_106:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s3
	s_cbranch_execz .LBB10_108
; %bb.107:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:32
	ds_load_b32 v3, v36 offset:128
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_108:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s4
	s_cbranch_execz .LBB10_110
; %bb.109:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:16
	ds_load_b32 v3, v36 offset:64
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_110:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s5
	s_cbranch_execz .LBB10_112
; %bb.111:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:8
	ds_load_b32 v3, v36 offset:32
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_112:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s6
	s_cbranch_execz .LBB10_114
; %bb.113:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:4
	ds_load_b32 v3, v36 offset:16
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_114:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s7
	s_cbranch_execz .LBB10_116
; %bb.115:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_2addr_b32 v[1:2], v34 offset1:2
	ds_load_b32 v3, v36 offset:8
	ds_load_b32 v4, v34 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v34, v1, v2 offset1:4
.LBB10_116:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s9, s2
	s_cbranch_execz .LBB10_118
; %bb.117:                              ;   in Loop: Header=BB10_6 Depth=1
	ds_load_b32 v3, v26 offset:32772
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v3, v1
	ds_store_b32 v34, v1
	ds_load_b32 v1, v26 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v34, v1 offset:1024
.LBB10_118:                             ;   in Loop: Header=BB10_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB10_3
; %bb.119:                              ;   in Loop: Header=BB10_6 Depth=1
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
	s_cbranch_vccnz .LBB10_121
; %bb.120:                              ;   in Loop: Header=BB10_6 Depth=1
	s_bfe_u32 s9, s11, 0x10010
	s_mov_b32 s35, 0
	s_add_i32 s9, s11, s9
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s9, 0x7fff
.LBB10_121:                             ;   in Loop: Header=BB10_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s35
	s_cbranch_vccnz .LBB10_2
; %bb.122:                              ;   in Loop: Header=BB10_6 Depth=1
	s_and_b32 s9, s11, 0xffff
	s_or_b32 s35, s11, 0x10000
	s_cmp_eq_u32 s9, 0
	s_cselect_b32 s9, s11, s35
	s_branch .LBB10_2
.LBB10_123:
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
.Lfunc_end10:
	.size	_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii, .Lfunc_end10-_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii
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
	s_getpc_b64 s[2:3]
	s_add_u32 s2, s2, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s3, s3, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s2, s[2:3], 0x0
	s_waitcnt lgkmcnt(0)
	s_cmp_eq_u32 s2, 0
	s_cbranch_scc1 .LBB11_125
; %bb.1:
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
	s_cbranch_scc1 .LBB11_102
; %bb.2:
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
	s_branch .LBB11_6
.LBB11_3:                               ;   in Loop: Header=BB11_6 Depth=1
	s_ashr_i32 s27, s26, 31
	v_mov_b32_e32 v10, s10
	s_lshl_b64 s[28:29], s[26:27], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s28, s22, s28
	s_addc_u32 s29, s23, s29
	global_store_d16_hi_b16 v9, v10, s[28:29]
.LBB11_4:                               ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
.LBB11_5:                               ;   in Loop: Header=BB11_6 Depth=1
	s_add_i32 s26, s26, s14
	s_waitcnt_vscnt null, 0x0
	s_cmp_ge_i32 s26, s13
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc1 .LBB11_103
.LBB11_6:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB11_8 Depth 2
                                        ;     Child Loop BB11_17 Depth 2
	s_and_not1_b32 vcc_lo, exec_lo, s30
	s_mov_b32 s24, s25
	s_cbranch_vccnz .LBB11_10
; %bb.7:                                ;   in Loop: Header=BB11_6 Depth=1
	s_mov_b32 s10, 0
	s_mov_b32 s11, s31
.LBB11_8:                               ;   Parent Loop BB11_6 Depth=1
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
	s_cbranch_scc1 .LBB11_8
; %bb.9:                                ;   in Loop: Header=BB11_6 Depth=1
	s_mul_i32 s24, s10, 6
.LBB11_10:                              ;   in Loop: Header=BB11_6 Depth=1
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
	s_cbranch_execz .LBB11_12
; %bb.11:                               ;   in Loop: Header=BB11_6 Depth=1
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
.LBB11_12:                              ;   in Loop: Header=BB11_6 Depth=1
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
	s_cbranch_execz .LBB11_64
; %bb.13:                               ;   in Loop: Header=BB11_6 Depth=1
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
	s_branch .LBB11_17
.LBB11_14:                              ;   in Loop: Header=BB11_17 Depth=2
	s_or_b32 exec_lo, exec_lo, s29
	s_delay_alu instid0(VALU_DEP_1)
	v_and_b32_e32 v33, 0xffff0000, v33
.LBB11_15:                              ;   in Loop: Header=BB11_17 Depth=2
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
.LBB11_16:                              ;   in Loop: Header=BB11_17 Depth=2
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
	s_cbranch_execz .LBB11_63
.LBB11_17:                              ;   Parent Loop BB11_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v31, v24, v30
	s_mov_b32 s12, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s24, v31
	s_cbranch_execz .LBB11_16
; %bb.18:                               ;   in Loop: Header=BB11_17 Depth=2
	s_mov_b32 s40, -1
	s_mov_b32 s29, 0
	s_cmp_lt_i32 s38, 1
	s_mov_b32 s39, 0
                                        ; implicit-def: $vgpr33
	s_cbranch_scc0 .LBB11_28
; %bb.19:                               ;   in Loop: Header=BB11_17 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB11_31
.LBB11_20:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB11_32
.LBB11_21:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB11_23
.LBB11_22:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v19, vcc_lo
	flat_load_b32 v33, v[31:32]
.LBB11_23:                              ;   in Loop: Header=BB11_17 Depth=2
	s_mov_b32 s40, -1
	s_mov_b32 s29, 0
	s_cmp_lt_i32 s38, 1
	s_mov_b32 s39, 0
                                        ; implicit-def: $vgpr31
	s_cbranch_scc0 .LBB11_33
; %bb.24:                               ;   in Loop: Header=BB11_17 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB11_36
.LBB11_25:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB11_37
.LBB11_26:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccz .LBB11_38
.LBB11_27:                              ;   in Loop: Header=BB11_17 Depth=2
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v32, v31
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccz .LBB11_39
	s_branch .LBB11_44
.LBB11_28:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
                                        ; implicit-def: $vgpr33
	s_cbranch_scc0 .LBB11_30
; %bb.29:                               ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v33, 16, v31
.LBB11_30:                              ;   in Loop: Header=BB11_17 Depth=2
	s_branch .LBB11_20
.LBB11_31:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB11_21
.LBB11_32:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v12, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v13, v15, vcc_lo
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v33, v31
	s_cbranch_execz .LBB11_22
	s_branch .LBB11_23
.LBB11_33:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
                                        ; implicit-def: $vgpr31
	s_cbranch_scc0 .LBB11_35
; %bb.34:                               ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v31, 16, v31
.LBB11_35:                              ;   in Loop: Header=BB11_17 Depth=2
	s_branch .LBB11_25
.LBB11_36:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB11_26
.LBB11_37:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v15, vcc_lo
	flat_load_u16 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v31, v31
	s_cbranch_execnz .LBB11_27
.LBB11_38:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v31, vcc_lo, v10, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v32, null, v11, v19, vcc_lo
	flat_load_b32 v31, v[31:32]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v32, v31
	s_and_not1_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccnz .LBB11_44
.LBB11_39:                              ;   in Loop: Header=BB11_17 Depth=2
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
	s_cbranch_scc0 .LBB11_54
; %bb.40:                               ;   in Loop: Header=BB11_17 Depth=2
	s_and_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB11_61
.LBB11_41:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccz .LBB11_62
.LBB11_42:                              ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB11_44
.LBB11_43:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v33, vcc_lo, v10, v18
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v34, null, v11, v19, vcc_lo
	flat_store_b32 v[33:34], v32
.LBB11_44:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_lt_i32 s38, 2
	s_mov_b32 s29, -1
                                        ; implicit-def: $vgpr33
	s_cbranch_scc1 .LBB11_48
; %bb.45:                               ;   in Loop: Header=BB11_17 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v33, v32
	s_cmp_eq_u32 s38, 2
	s_cbranch_scc0 .LBB11_47
; %bb.46:                               ;   in Loop: Header=BB11_17 Depth=2
	v_cvt_f16_f32_e32 v33, v32
	s_delay_alu instid0(VALU_DEP_1)
	v_cvt_f32_f16_e32 v33, v33
.LBB11_47:                              ;   in Loop: Header=BB11_17 Depth=2
	s_mov_b32 s29, 0
.LBB11_48:                              ;   in Loop: Header=BB11_17 Depth=2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s29
	s_cbranch_vccnz .LBB11_15
; %bb.49:                               ;   in Loop: Header=BB11_17 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_mov_b32_e32 v33, v32
	s_cmp_lg_u32 s38, 1
	s_cbranch_scc1 .LBB11_15
; %bb.50:                               ;   in Loop: Header=BB11_17 Depth=2
	v_and_b32_e32 v33, 0x7f800000, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v33
                                        ; implicit-def: $vgpr33
	s_and_saveexec_b32 s29, vcc_lo
	s_xor_b32 s29, exec_lo, s29
; %bb.51:                               ;   in Loop: Header=BB11_17 Depth=2
	v_bfe_u32 v33, v32, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v33, v32, v33, 0x7fff
; %bb.52:                               ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_saveexec_b32 s29, s29
	s_cbranch_execz .LBB11_14
; %bb.53:                               ;   in Loop: Header=BB11_17 Depth=2
	v_and_b32_e32 v33, 0xffff, v32
	v_or_b32_e32 v34, 0x10000, v32
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v33
	v_cndmask_b32_e32 v33, v34, v32, vcc_lo
	s_branch .LBB11_14
.LBB11_54:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_eq_u32 s38, 1
	s_mov_b32 s39, -1
	s_cbranch_scc0 .LBB11_60
; %bb.55:                               ;   in Loop: Header=BB11_17 Depth=2
	v_and_b32_e32 v33, 0x7f800000, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v33
                                        ; implicit-def: $vgpr33
	s_and_saveexec_b32 s39, vcc_lo
	s_xor_b32 s39, exec_lo, s39
; %bb.56:                               ;   in Loop: Header=BB11_17 Depth=2
	v_bfe_u32 v33, v32, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v33, v32, v33, 0x7fff
; %bb.57:                               ;   in Loop: Header=BB11_17 Depth=2
	s_and_not1_saveexec_b32 s39, s39
; %bb.58:                               ;   in Loop: Header=BB11_17 Depth=2
	v_and_b32_e32 v33, 0xffff, v32
	v_or_b32_e32 v34, 0x10000, v32
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v33
	v_cndmask_b32_e32 v33, v34, v32, vcc_lo
; %bb.59:                               ;   in Loop: Header=BB11_17 Depth=2
	s_or_b32 exec_lo, exec_lo, s39
	v_add_co_u32 v34, vcc_lo, v10, v14
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v35, null, v11, v15, vcc_lo
	s_mov_b32 s39, 0
	flat_store_d16_hi_b16 v[34:35], v33
.LBB11_60:                              ;   in Loop: Header=BB11_17 Depth=2
	s_branch .LBB11_41
.LBB11_61:                              ;   in Loop: Header=BB11_17 Depth=2
	s_cmp_lg_u32 s38, 0
	s_mov_b32 s29, -1
	s_cselect_b32 s39, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s39
	s_cbranch_vccnz .LBB11_42
.LBB11_62:                              ;   in Loop: Header=BB11_17 Depth=2
	v_add_co_u32 v33, vcc_lo, v10, v14
	v_cvt_f16_f32_e32 v35, v32
	v_add_co_ci_u32_e64 v34, null, v11, v15, vcc_lo
	flat_store_b16 v[33:34], v35
	s_cbranch_execz .LBB11_43
	s_branch .LBB11_44
.LBB11_63:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s28
.LBB11_64:                              ;   in Loop: Header=BB11_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s27
	s_and_b32 s10, s33, s10
	s_and_b32 vcc_lo, exec_lo, s10
	s_cbranch_vccz .LBB11_5
; %bb.65:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_store_b32 v21, v26
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s3
	s_cbranch_execz .LBB11_67
; %bb.66:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_stride64_b32 v[10:11], v21 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_67:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB11_69
; %bb.68:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_stride64_b32 v[10:11], v21 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_69:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB11_71
; %bb.70:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_71:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB11_73
; %bb.72:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_73:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB11_75
; %bb.74:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_75:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s8
	s_cbranch_execz .LBB11_77
; %bb.76:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_77:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB11_79
; %bb.78:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[10:11], v21 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v11, v10
	ds_store_b32 v21, v10
.LBB11_79:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB11_81
; %bb.80:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_b32 v10, v9 offset:1028
	ds_load_b32 v11, v21
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v10, v10, v11
	ds_store_b32 v21, v10
.LBB11_81:                              ;   in Loop: Header=BB11_6 Depth=1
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
	s_cbranch_execz .LBB11_83
; %bb.82:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_stride64_b32 v[11:12], v22 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_83:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s4
	s_cbranch_execz .LBB11_85
; %bb.84:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_stride64_b32 v[11:12], v22 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_85:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s5
	s_cbranch_execz .LBB11_87
; %bb.86:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_87:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s6
	s_cbranch_execz .LBB11_89
; %bb.88:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_89:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s7
	s_cbranch_execz .LBB11_91
; %bb.90:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_91:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s8
	s_cbranch_execz .LBB11_93
; %bb.92:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_93:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s9
	s_cbranch_execz .LBB11_95
; %bb.94:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_2addr_b32 v[11:12], v22 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v12, v11
	ds_store_b32 v22, v11
.LBB11_95:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s10, s2
	s_cbranch_execz .LBB11_97
; %bb.96:                               ;   in Loop: Header=BB11_6 Depth=1
	ds_load_b32 v11, v9 offset:2052
	ds_load_b32 v12, v22
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v12
	ds_store_b32 v22, v11
.LBB11_97:                              ;   in Loop: Header=BB11_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s10
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB11_4
; %bb.98:                               ;   in Loop: Header=BB11_6 Depth=1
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
	s_cbranch_vccnz .LBB11_100
; %bb.99:                               ;   in Loop: Header=BB11_6 Depth=1
	s_bfe_u32 s10, s12, 0x10010
	s_mov_b32 s24, 0
	s_add_i32 s10, s12, s10
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s10, 0x7fff
.LBB11_100:                             ;   in Loop: Header=BB11_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s24
	s_cbranch_vccnz .LBB11_3
; %bb.101:                              ;   in Loop: Header=BB11_6 Depth=1
	s_and_b32 s10, s12, 0xffff
	s_or_b32 s24, s12, 0x10000
	s_cmp_eq_u32 s10, 0
	s_cselect_b32 s10, s12, s24
	s_branch .LBB11_3
.LBB11_102:
	v_mov_b32_e32 v1, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v2, v1
	v_mov_b32_e32 v3, v1
	v_mov_b32_e32 v4, v1
	v_mov_b32_e32 v5, v1
	v_mov_b32_e32 v6, v1
	v_mov_b32_e32 v7, v1
	v_mov_b32_e32 v8, v1
.LBB11_103:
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
	s_branch .LBB11_105
.LBB11_104:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s14
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lg_u32 s13, 8
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc0 .LBB11_125
.LBB11_105:                             ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB11_124 Depth 2
	s_mov_b32 m0, s13
	v_movrels_b32_e32 v9, v1
	ds_store_b32 v20, v9
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB11_107
; %bb.106:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_stride64_b32 v[9:10], v20 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_107:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB11_109
; %bb.108:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_stride64_b32 v[9:10], v20 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_109:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB11_111
; %bb.110:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_111:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB11_113
; %bb.112:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_113:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB11_115
; %bb.114:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_115:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB11_117
; %bb.116:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_117:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB11_119
; %bb.118:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_2addr_b32 v[9:10], v20 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v10, v9
	ds_store_b32 v20, v9
.LBB11_119:                             ;   in Loop: Header=BB11_105 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB11_121
; %bb.120:                              ;   in Loop: Header=BB11_105 Depth=1
	ds_load_b32 v9, v0 offset:4
	ds_load_b32 v10, v20
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v9, v9, v10
	ds_store_b32 v20, v9
.LBB11_121:                             ;   in Loop: Header=BB11_105 Depth=1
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
	s_cbranch_execz .LBB11_104
; %bb.122:                              ;   in Loop: Header=BB11_105 Depth=1
	s_mov_b32 s16, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v10, s16, 0
	v_cmp_eq_u32_e64 s7, 0, v10
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB11_104
; %bb.123:                              ;   in Loop: Header=BB11_105 Depth=1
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
.LBB11_124:                             ;   Parent Loop BB11_105 Depth=1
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
	s_cbranch_execnz .LBB11_124
	s_branch .LBB11_104
.LBB11_125:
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
.Lfunc_end11:
	.size	_Z16blapo_update_inePKxPKiiPKfPviiPfi, .Lfunc_end11-_Z16blapo_update_inePKxPKiiPKfPviiPfi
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
; codeLenInByte = 4284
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
	.protected	_Z16blapo_ine_reducePfPKfS1_S_S_i ; -- Begin function _Z16blapo_ine_reducePfPKfS1_S_S_i
	.globl	_Z16blapo_ine_reducePfPKfS1_S_S_i
	.p2align	8
	.type	_Z16blapo_ine_reducePfPKfS1_S_S_i,@function
_Z16blapo_ine_reducePfPKfS1_S_S_i:      ; @_Z16blapo_ine_reducePfPKfS1_S_S_i
; %bb.0:
	s_getpc_b64 s[4:5]
	s_add_u32 s4, s4, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s5, s5, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s3, s[4:5], 0x0
	s_waitcnt lgkmcnt(0)
	s_cmp_eq_u32 s3, 0
	s_cbranch_scc1 .LBB12_26
; %bb.1:
	s_clause 0x2
	s_load_b32 s14, s[0:1], 0x28
	s_load_b64 s[12:13], s[0:1], 0x20
	s_load_b256 s[4:11], s[0:1], 0x0
	v_mov_b32_e32 v3, 0
	s_mov_b32 s2, s15
	s_waitcnt lgkmcnt(0)
	v_cmp_gt_i32_e64 s0, s14, v0
	s_and_saveexec_b32 s3, s0
	s_cbranch_execz .LBB12_5
; %bb.2:
	v_mad_u64_u32 v[1:2], null, s14, s2, v[0:1]
	v_dual_mov_b32 v3, 0 :: v_dual_mov_b32 v4, v0
	s_mov_b32 s15, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v2, 31, v1
	v_lshlrev_b64 v[1:2], 2, v[1:2]
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v1, vcc_lo, s4, v1
	v_add_co_ci_u32_e64 v2, null, s5, v2, vcc_lo
.LBB12_3:                               ; =>This Inner Loop Header: Depth=1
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
	s_cbranch_execnz .LBB12_3
; %bb.4:
	s_or_b32 exec_lo, exec_lo, s15
.LBB12_5:
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s3
	v_lshlrev_b32_e32 v1, 2, v0
	s_mov_b32 s1, exec_lo
	ds_store_b32 v1, v3
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 0x80, v0
	s_cbranch_execz .LBB12_7
; %bb.6:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_7:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 64, v0
	s_cbranch_execz .LBB12_9
; %bb.8:
	ds_load_2addr_stride64_b32 v[2:3], v1 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_9:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 32, v0
	s_cbranch_execz .LBB12_11
; %bb.10:
	ds_load_2addr_b32 v[2:3], v1 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_11:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 16, v0
	s_cbranch_execz .LBB12_13
; %bb.12:
	ds_load_2addr_b32 v[2:3], v1 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_13:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 8, v0
	s_cbranch_execz .LBB12_15
; %bb.14:
	ds_load_2addr_b32 v[2:3], v1 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_15:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 4, v0
	s_cbranch_execz .LBB12_17
; %bb.16:
	ds_load_2addr_b32 v[2:3], v1 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_17:
	s_or_b32 exec_lo, exec_lo, s1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 s1, exec_lo
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	v_cmpx_gt_u32_e32 2, v0
	s_cbranch_execz .LBB12_19
; %bb.18:
	ds_load_2addr_b32 v[2:3], v1 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v3, v2
	ds_store_b32 v1, v2
.LBB12_19:
	s_or_b32 exec_lo, exec_lo, s1
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s1, vcc_lo
	s_cbranch_execz .LBB12_21
; %bb.20:
	v_mov_b32_e32 v2, 0
	ds_load_b32 v2, v2 offset:4
	ds_load_b32 v3, v1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v2, v2, v3
	ds_store_b32 v1, v2
.LBB12_21:
	s_or_b32 exec_lo, exec_lo, s1
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s15, vcc_lo
	s_cbranch_execz .LBB12_23
; %bb.22:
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
.LBB12_23:
	s_or_b32 exec_lo, exec_lo, s15
	s_and_saveexec_b32 s1, s0
	s_cbranch_execz .LBB12_26
; %bb.24:
	v_mad_u64_u32 v[1:2], null, s14, s2, v[0:1]
	v_mov_b32_e32 v3, 0
	s_mov_b32 s1, 0
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v2, 31, v1
	v_lshlrev_b64 v[1:2], 2, v[1:2]
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_co_u32 v1, vcc_lo, s4, v1
	v_add_co_ci_u32_e64 v2, null, s5, v2, vcc_lo
.LBB12_25:                              ; =>This Inner Loop Header: Depth=1
	v_add_nc_u32_e32 v0, 0x100, v0
	global_store_b32 v[1:2], v3, off
	v_add_co_u32 v1, s0, 0x400, v1
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v2, null, 0, v2, s0
	v_cmp_le_i32_e32 vcc_lo, s14, v0
	s_or_b32 s1, vcc_lo, s1
	s_and_not1_b32 exec_lo, exec_lo, s1
	s_cbranch_execnz .LBB12_25
.LBB12_26:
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
.Lfunc_end12:
	.size	_Z16blapo_ine_reducePfPKfS1_S_S_i, .Lfunc_end12-_Z16blapo_ine_reducePfPKfS1_S_S_i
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
; codeLenInByte = 1248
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
	.section	.text._Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,"axG",@progbits,_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,comdat
	.protected	_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii ; -- Begin function _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
	.globl	_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
	.p2align	8
	.type	_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,@function
_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii: ; @_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
; %bb.0:
	s_getpc_b64 s[2:3]
	s_add_u32 s2, s2, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s3, s3, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s2, s[2:3], 0x0
	s_clause 0x1
	s_load_b512 s[16:31], s[0:1], 0x18
	s_load_b64 s[34:35], s[0:1], 0x68
	s_waitcnt lgkmcnt(0)
	s_cmp_lg_u32 s2, 0
	s_cbranch_scc0 .LBB13_173
; %bb.1:
	s_load_b64 s[40:41], s[0:1], 0x58
	v_lshlrev_b32_e32 v41, 2, v0
	v_cmp_gt_u32_e64 s2, 0x80, v0
	v_cmp_gt_u32_e64 s3, 64, v0
	v_cmp_gt_u32_e64 s4, 32, v0
	v_cmp_gt_u32_e64 s5, 16, v0
	v_cmp_gt_u32_e64 s6, 8, v0
	v_cmp_gt_u32_e64 s7, 4, v0
	v_cmp_gt_u32_e64 s8, 2, v0
	s_mov_b32 s43, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s41
	s_cbranch_scc1 .LBB13_174
; %bb.2:
	s_clause 0x2
	s_load_b32 s54, s[0:1], 0x10
	s_load_b128 s[36:39], s[0:1], 0x0
	s_load_b32 s14, s[0:1], 0x70
	v_dual_mov_b32 v34, 0 :: v_dual_add_nc_u32 v45, 0x800, v41
	v_cmp_eq_u32_e64 s9, 0, v0
	v_dual_mov_b32 v33, -1.0 :: v_dual_add_nc_u32 v42, 0x400, v41
	v_add_nc_u32_e64 v43, 0x1400, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_dual_mov_b32 v1, v34 :: v_dual_add_nc_u32 v44, 0x400, v41
	v_dual_mov_b32 v3, v34 :: v_dual_add_nc_u32 v46, 0xc00, v41
	v_dual_mov_b32 v2, v34 :: v_dual_add_nc_u32 v47, 0x1000, v41
	v_mov_b32_e32 v4, v34
	v_mov_b32_e32 v5, v34
	v_mov_b32_e32 v6, v34
	v_mov_b32_e32 v7, v34
	v_mov_b32_e32 v8, v34
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s54, 1
	s_mov_b32 s44, s15
	s_cselect_b32 s33, -1, 0
	s_add_i32 s54, s54, -1
	s_cmp_eq_u32 s40, 0
	s_cselect_b32 s10, -1, 0
	s_cmp_lg_u32 s40, 0
	s_cselect_b32 s40, -1, 0
	s_add_u32 s55, s38, 16
	s_addc_u32 s56, s39, 0
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s42, s43
	s_cbranch_vccnz .LBB13_6
.LBB13_3:
	s_mov_b32 s11, 0
	s_mov_b32 s12, s54
.LBB13_4:                               ; =>This Inner Loop Header: Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s13, s11, s12
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s13, s13, 1
	s_mul_i32 s42, s13, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[46:47], s[42:43], 2
	s_add_u32 s46, s55, s46
	s_addc_u32 s47, s56, s47
	s_add_i32 s45, s13, -1
	global_load_b32 v9, v34, s[46:47]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s42, v9
	s_cmp_gt_i32 s42, s44
	s_cselect_b32 s12, s45, s12
	s_cselect_b32 s11, s11, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s11, s12
	s_cbranch_scc1 .LBB13_4
; %bb.5:
	s_mul_i32 s42, s11, 6
.LBB13_6:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB13_19 Depth 2
                                        ;     Child Loop BB13_84 Depth 2
                                        ;     Child Loop BB13_135 Depth 2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[12:13], s[42:43], 2
	s_add_u32 s12, s38, s12
	s_addc_u32 s13, s39, s13
	global_load_b96 v[27:29], v34, s[12:13]
	s_waitcnt vmcnt(0)
	v_cmp_lt_i32_e32 vcc_lo, 0x1000, v29
	v_readfirstlane_b32 s57, v27
	v_readfirstlane_b32 s58, v28
	s_cbranch_vccnz .LBB13_40
; %bb.7:                                ;   in Loop: Header=BB13_6 Depth=1
	global_load_b64 v[39:40], v34, s[12:13] offset:16
	s_lshl_b64 s[12:13], s[42:43], 3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s52, s36, s12
	s_addc_u32 s53, s37, s13
	s_clause 0x2
	global_load_b128 v[17:20], v34, s[52:53]
	global_load_b64 v[35:36], v34, s[52:53] offset:32
	global_load_b128 v[25:28], v34, s[52:53] offset:16
	s_waitcnt vmcnt(3)
	v_readfirstlane_b32 s48, v40
	s_mul_i32 s12, s48, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s13, s12, 31
	s_lshl_b64 s[12:13], s[12:13], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s46, s16, s12
	s_addc_u32 s47, s17, s13
	s_ashr_i32 s49, s48, 31
	s_clause 0x1
	global_load_b64 v[37:38], v34, s[46:47] offset:16
	global_load_b128 v[21:24], v34, s[46:47]
	s_lshl_b64 s[50:51], s[48:49], 2
	s_clause 0x1
	global_load_b128 v[13:16], v34, s[46:47] offset:44
	global_load_b128 v[9:12], v34, s[46:47] offset:28
	s_add_u32 s12, s18, s50
	s_addc_u32 s13, s19, s51
	s_clause 0x1
	global_load_b96 v[30:32], v34, s[46:47] offset:60
	global_load_b32 v50, v34, s[12:13]
	s_and_saveexec_b32 s13, s9
	s_cbranch_execz .LBB13_15
; %bb.8:                                ;   in Loop: Header=BB13_6 Depth=1
	s_ashr_i32 s45, s44, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[60:61], s[44:45], 2
	s_lshl_b64 s[62:63], s[44:45], 1
	s_add_u32 s64, s20, s50
	s_addc_u32 s65, s21, s51
	s_add_u32 s66, s22, s50
	s_addc_u32 s67, s23, s51
	s_waitcnt vmcnt(6)
	v_add_co_u32 v48, vcc_lo, v25, s60
	s_add_u32 s68, s28, s50
	s_addc_u32 s69, s29, s51
	v_add_co_ci_u32_e64 v49, null, s61, v26, vcc_lo
	v_add_co_u32 v53, vcc_lo, v27, s62
	global_load_b32 v57, v34, s[68:69]
	v_add_co_ci_u32_e64 v54, null, s63, v28, vcc_lo
	v_add_co_u32 v55, vcc_lo, v35, s60
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v56, null, s61, v36, vcc_lo
	s_clause 0x1
	global_load_b32 v52, v34, s[64:65]
	global_load_b32 v51, v34, s[66:67]
	flat_load_b32 v48, v[48:49]
	flat_load_u16 v49, v[53:54]
	flat_load_b32 v40, v[55:56]
	s_waitcnt vmcnt(5)
	v_cmp_ne_u32_e32 vcc_lo, s44, v57
	s_cbranch_vccnz .LBB13_10
; %bb.9:                                ;   in Loop: Header=BB13_6 Depth=1
	v_dual_sub_f32 v53, 1.0, v22 :: v_dual_sub_f32 v54, 1.0, v23
	s_add_u32 s60, s26, s50
	s_addc_u32 s61, s27, s51
	s_add_u32 s62, s24, s50
	s_waitcnt vmcnt(3)
	v_dual_fmac_f32 v53, v22, v52 :: v_dual_fmac_f32 v54, v23, v51
	s_addc_u32 s63, s25, s51
	s_clause 0x1
	global_store_b32 v34, v53, s[62:63]
	global_store_b32 v34, v54, s[60:61]
.LBB13_10:                              ;   in Loop: Header=BB13_6 Depth=1
	s_waitcnt vmcnt(4)
	v_dual_max_f32 v52, v52, v52 :: v_dual_max_f32 v53, v38, v38
	s_waitcnt vmcnt(3)
	v_max_f32_e32 v51, v51, v51
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_dual_max_f32 v40, v40, v40 :: v_dual_lshlrev_b32 v49, 16, v49
	v_dual_max_f32 v11, v11, v11 :: v_dual_max_f32 v52, v52, v53
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_dual_max_f32 v51, v51, v53 :: v_dual_max_f32 v16, v16, v16
	v_div_scale_f32 v53, null, v52, v52, v48
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_3)
	v_div_scale_f32 v54, null, v51, v51, v49
	v_div_scale_f32 v59, vcc_lo, v48, v52, v48
	v_rcp_f32_e32 v55, v53
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_3) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v56, v54
	s_waitcnt_depctr 0xfff
	v_fma_f32 v57, -v53, v55, 1.0
	v_fma_f32 v58, -v54, v56, 1.0
	v_dual_fmac_f32 v56, v58, v56 :: v_dual_fmac_f32 v55, v57, v55
	v_div_scale_f32 v57, s11, v49, v51, v49
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v60, v57, v56
	v_fma_f32 v62, -v54, v60, v57
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_fmac_f32_e32 v60, v62, v56
	v_mul_f32_e32 v58, v59, v55
	v_fma_f32 v54, -v54, v60, v57
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v61, -v53, v58, v59
	v_fmac_f32_e32 v58, v61, v55
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v53, -v53, v58, v59
	v_div_fmas_f32 v53, v53, v55, v58
	s_mov_b32 vcc_lo, s11
	v_div_fmas_f32 v54, v54, v56, v60
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_div_fixup_f32 v48, v53, v52, v48
	v_div_fixup_f32 v49, v54, v51, v49
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_f32_e32 v48, v24, v48
	v_dual_add_f32 v49, v24, v49 :: v_dual_max_f32 v48, 0, v48
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v49, 0, v49
	v_mul_f32_e32 v51, 0x4f800000, v48
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v48
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_mul_f32_e32 v52, 0x4f800000, v49
	v_cmp_gt_f32_e64 s11, 0xf800000, v49
	v_cndmask_b32_e32 v48, v48, v51, vcc_lo
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v49, v49, v52, s11
	v_sqrt_f32_e32 v51, v48
	s_delay_alu instid0(VALU_DEP_1)
	v_sqrt_f32_e32 v52, v49
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v53, -1, v51
	v_add_nc_u32_e32 v55, 1, v51
	v_add_nc_u32_e32 v54, -1, v52
	v_add_nc_u32_e32 v56, 1, v52
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_fma_f32 v57, -v53, v51, v48
	v_fma_f32 v59, -v55, v51, v48
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_fma_f32 v58, -v54, v52, v49
	v_fma_f32 v60, -v56, v52, v49
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s12, 0, v57
	v_cndmask_b32_e64 v51, v51, v53, s12
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cmp_ge_f32_e64 s12, 0, v58
	v_cndmask_b32_e64 v52, v52, v54, s12
	v_cmp_lt_f32_e64 s12, 0, v59
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e64 v51, v51, v55, s12
	v_cmp_lt_f32_e64 s12, 0, v60
	v_mul_f32_e32 v53, 0x37800000, v51
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_4)
	v_cndmask_b32_e32 v51, v51, v53, vcc_lo
	v_mul_f32_e32 v53, v12, v50
	v_cndmask_b32_e64 v52, v52, v56, s12
	v_cmp_class_f32_e64 vcc_lo, v48, 0x260
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v54, 0x37800000, v52
	v_cndmask_b32_e64 v52, v52, v54, s11
	v_cndmask_b32_e32 v48, v51, v48, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v49, 0x260
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cndmask_b32_e32 v49, v52, v49, vcc_lo
	v_dual_max_f32 v51, v11, v53 :: v_dual_mul_f32 v30, v30, v48
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v31, v31, v49
	v_max3_f32 v31, v30, v31, v51
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_max_f32 v30, v40, v11 :: v_dual_min_f32 v31, v31, v16
	v_cmp_ngt_f32_e32 vcc_lo, v31, v30
	v_max_f32_e32 v40, v31, v31
                                        ; implicit-def: $vgpr31
	s_and_saveexec_b32 s11, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_xor_b32 s11, exec_lo, s11
; %bb.11:                               ;   in Loop: Header=BB13_6 Depth=1
	v_sub_f32_e32 v31, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v30, v31, v30
	v_max_f32_e32 v31, v40, v30
                                        ; implicit-def: $vgpr30
                                        ; implicit-def: $vgpr40
; %bb.12:                               ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_saveexec_b32 s11, s11
; %bb.13:                               ;   in Loop: Header=BB13_6 Depth=1
	v_add_f32_e32 v15, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v15, v15, v30
	v_min_f32_e32 v31, v40, v15
; %bb.14:                               ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v15, v31, v31
	v_maxmin_f32 v11, v15, v11, v16
	ds_store_2addr_b32 v43, v11, v32 offset1:4
.LBB13_15:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v51, v34 offset:5120
	v_sub_nc_u32_e32 v15, s44, v39
	v_cmp_lt_i32_e64 s11, v0, v29
	v_dual_mov_b32 v11, 0 :: v_dual_mov_b32 v32, 0
	v_dual_mov_b32 v49, 0 :: v_dual_mov_b32 v52, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_mul_lo_u32 v39, v29, v15
	v_mov_b32_e32 v53, 0
	s_waitcnt lgkmcnt(0)
	v_max_f32_e64 v40, -v51, -v51
	v_max_f32_e32 v48, v51, v51
	s_and_saveexec_b32 s13, s11
	s_cbranch_execz .LBB13_42
; %bb.16:                               ;   in Loop: Header=BB13_6 Depth=1
	s_delay_alu instid0(VALU_DEP_4) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_mov_b32 v11, 0 :: v_dual_add_nc_u32 v30, v0, v39
	v_dual_mov_b32 v32, 0 :: v_dual_mov_b32 v49, 0
	v_dual_mov_b32 v52, 0 :: v_dual_mov_b32 v53, 0
	v_ashrrev_i32_e32 v31, 31, v30
	v_mov_b32_e32 v54, v0
	s_mov_b32 s42, 0
	s_delay_alu instid0(VALU_DEP_2)
	v_lshlrev_b64 v[15:16], 1, v[30:31]
	v_lshlrev_b64 v[30:31], 2, v[30:31]
	s_branch .LBB13_19
.LBB13_17:                              ;   in Loop: Header=BB13_19 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_max_f32 v57, v55, v55 :: v_dual_and_b32 v58, 0x7fffffff, v56
	v_cmp_gt_f32_e64 s45, |v55|, v51
	v_dual_fmac_f32 v32, v55, v55 :: v_dual_fmac_f32 v49, v56, v56
	v_maxmin_f32 v57, v57, v40, v48
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v58
	v_cndmask_b32_e64 v59, 0, 1.0, s45
	v_cmp_class_f32_e64 s45, v55, 0x1f8
	v_add_f32_e32 v55, 1.0, v53
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_dual_fmac_f32 v11, v57, v57 :: v_dual_add_f32 v52, v52, v59
	s_and_b32 vcc_lo, s45, vcc_lo
	v_cndmask_b32_e32 v53, v55, v53, vcc_lo
.LBB13_18:                              ;   in Loop: Header=BB13_19 Depth=2
	s_or_b32 exec_lo, exec_lo, s12
	v_add_nc_u32_e32 v54, 0x100, v54
	v_add_co_u32 v15, vcc_lo, 0x200, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v16, null, 0, v16, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v54, v29
	v_add_co_u32 v30, s12, 0x400, v30
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v31, null, 0, v31, s12
	s_or_b32 s42, vcc_lo, s42
	s_and_not1_b32 exec_lo, exec_lo, s42
	s_cbranch_execz .LBB13_41
.LBB13_19:                              ;   Parent Loop BB13_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v55, v39, v54
	s_mov_b32 s12, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s57, v55
	s_cbranch_execz .LBB13_18
; %bb.20:                               ;   in Loop: Header=BB13_19 Depth=2
	s_mov_b32 s59, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr55
	s_cbranch_scc0 .LBB13_29
; %bb.21:                               ;   in Loop: Header=BB13_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s59
	s_cbranch_vccnz .LBB13_32
.LBB13_22:                              ;   in Loop: Header=BB13_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB13_33
.LBB13_23:                              ;   in Loop: Header=BB13_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB13_25
.LBB13_24:                              ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v55, vcc_lo, v19, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v56, null, v20, v31, vcc_lo
	flat_load_b32 v55, v[55:56]
.LBB13_25:                              ;   in Loop: Header=BB13_19 Depth=2
	s_mov_b32 s59, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr56
	s_cbranch_scc0 .LBB13_34
; %bb.26:                               ;   in Loop: Header=BB13_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s59
	s_cbranch_vccnz .LBB13_37
.LBB13_27:                              ;   in Loop: Header=BB13_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB13_38
.LBB13_28:                              ;   in Loop: Header=BB13_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB13_17
	s_branch .LBB13_39
.LBB13_29:                              ;   in Loop: Header=BB13_19 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr55
	s_cbranch_scc0 .LBB13_31
; %bb.30:                               ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v55, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v56, null, v20, v16, vcc_lo
	s_mov_b32 s49, 0
	flat_load_u16 v55, v[55:56]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v55, 16, v55
.LBB13_31:                              ;   in Loop: Header=BB13_19 Depth=2
	s_branch .LBB13_22
.LBB13_32:                              ;   in Loop: Header=BB13_19 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_23
.LBB13_33:                              ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v55, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v56, null, v20, v16, vcc_lo
	flat_load_u16 v55, v[55:56]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v55, v55
	s_cbranch_execz .LBB13_24
	s_branch .LBB13_25
.LBB13_34:                              ;   in Loop: Header=BB13_19 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr56
	s_cbranch_scc0 .LBB13_36
; %bb.35:                               ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v56, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v57, null, v18, v16, vcc_lo
	s_mov_b32 s49, 0
	flat_load_u16 v56, v[56:57]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v56, 16, v56
.LBB13_36:                              ;   in Loop: Header=BB13_19 Depth=2
	s_branch .LBB13_27
.LBB13_37:                              ;   in Loop: Header=BB13_19 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_28
.LBB13_38:                              ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v56, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v57, null, v18, v16, vcc_lo
	flat_load_u16 v56, v[56:57]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v56, v56
	s_cbranch_execnz .LBB13_17
.LBB13_39:                              ;   in Loop: Header=BB13_19 Depth=2
	v_add_co_u32 v56, vcc_lo, v17, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v57, null, v18, v31, vcc_lo
	flat_load_b32 v56, v[56:57]
	s_branch .LBB13_17
.LBB13_40:                              ;   in Loop: Header=BB13_6 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_add_i32 s44, s44, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s44, s41
	s_cbranch_scc0 .LBB13_172
	s_branch .LBB13_175
.LBB13_41:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s42
.LBB13_42:                              ;   in Loop: Header=BB13_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s13
	ds_store_2addr_stride64_b32 v41, v11, v32 offset1:4
	ds_store_2addr_stride64_b32 v41, v49, v52 offset0:8 offset1:12
	ds_store_b32 v41, v53 offset:4096
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB13_44
; %bb.43:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v41 offset1:2
	ds_load_2addr_stride64_b32 v[30:31], v41 offset0:4 offset1:6
	ds_load_2addr_stride64_b32 v[52:53], v41 offset0:8 offset1:10
	ds_load_2addr_stride64_b32 v[54:55], v41 offset0:12 offset1:14
	ds_load_2addr_stride64_b32 v[56:57], v41 offset0:16 offset1:18
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_44:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s3
	s_cbranch_execz .LBB13_46
; %bb.45:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v41 offset1:1
	ds_load_2addr_stride64_b32 v[30:31], v41 offset0:4 offset1:5
	ds_load_2addr_stride64_b32 v[52:53], v41 offset0:8 offset1:9
	ds_load_2addr_stride64_b32 v[54:55], v41 offset0:12 offset1:13
	ds_load_2addr_stride64_b32 v[56:57], v41 offset0:16 offset1:17
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_46:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s4
	s_cbranch_execz .LBB13_48
; %bb.47:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[15:16], v41 offset1:32
	ds_load_2addr_b32 v[30:31], v44 offset1:32
	ds_load_2addr_b32 v[52:53], v45 offset1:32
	ds_load_2addr_b32 v[54:55], v46 offset1:32
	ds_load_2addr_b32 v[56:57], v47 offset1:32
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_48:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s5
	s_cbranch_execz .LBB13_50
; %bb.49:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[15:16], v41 offset1:16
	ds_load_2addr_b32 v[30:31], v44 offset1:16
	ds_load_2addr_b32 v[52:53], v45 offset1:16
	ds_load_2addr_b32 v[54:55], v46 offset1:16
	ds_load_2addr_b32 v[56:57], v47 offset1:16
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_50:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s6
	s_cbranch_execz .LBB13_52
; %bb.51:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[15:16], v41 offset1:8
	ds_load_2addr_b32 v[30:31], v44 offset1:8
	ds_load_2addr_b32 v[52:53], v45 offset1:8
	ds_load_2addr_b32 v[54:55], v46 offset1:8
	ds_load_2addr_b32 v[56:57], v47 offset1:8
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_52:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s7
	s_cbranch_execz .LBB13_54
; %bb.53:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[15:16], v41 offset1:4
	ds_load_2addr_b32 v[30:31], v44 offset1:4
	ds_load_2addr_b32 v[52:53], v45 offset1:4
	ds_load_2addr_b32 v[54:55], v46 offset1:4
	ds_load_2addr_b32 v[56:57], v47 offset1:4
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_54:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s8
	s_cbranch_execz .LBB13_56
; %bb.55:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[15:16], v41 offset1:2
	ds_load_2addr_b32 v[30:31], v44 offset1:2
	ds_load_2addr_b32 v[52:53], v45 offset1:2
	ds_load_2addr_b32 v[54:55], v46 offset1:2
	ds_load_2addr_b32 v[56:57], v47 offset1:2
	s_waitcnt lgkmcnt(4)
	v_add_f32_e32 v11, v16, v15
	s_waitcnt lgkmcnt(2)
	v_dual_add_f32 v15, v31, v30 :: v_dual_add_f32 v16, v53, v52
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v30, v55, v54 :: v_dual_add_f32 v31, v57, v56
	ds_store_2addr_stride64_b32 v41, v11, v15 offset1:4
	ds_store_2addr_stride64_b32 v41, v16, v30 offset0:8 offset1:12
	ds_store_b32 v41, v31 offset:4096
.LBB13_56:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s9
	s_cbranch_execz .LBB13_58
; %bb.57:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_stride64_b32 v[15:16], v41 offset1:4
	ds_load_b32 v11, v34 offset:4
	ds_load_b32 v30, v41 offset:4096
	s_waitcnt lgkmcnt(1)
	v_add_f32_e32 v11, v11, v15
	ds_store_b32 v41, v11
	ds_load_b32 v11, v34 offset:1028
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v16
	ds_store_b32 v41, v11 offset:1024
	ds_load_b32 v11, v34 offset:2052
	ds_load_2addr_stride64_b32 v[15:16], v41 offset0:8 offset1:12
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v15
	ds_store_b32 v41, v11 offset:2048
	ds_load_b32 v11, v34 offset:3076
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v16
	ds_store_b32 v41, v11 offset:3072
	ds_load_b32 v11, v34 offset:4100
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v11, v11, v30
	ds_store_b32 v41, v11 offset:4096
.LBB13_58:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_sub_nc_u32_e32 v11, s57, v39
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
	v_fma_f32 v30, -v15, v16, 1.0
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v16, v30, v16
	v_div_scale_f32 v30, vcc_lo, 1.0, v11, 1.0
	v_mul_f32_e32 v31, v30, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v32, -v15, v31, v30
	v_fmac_f32_e32 v31, v32, v16
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v15, -v15, v31, v30
	v_div_fmas_f32 v15, v15, v16, v31
	s_delay_alu instid0(VALU_DEP_1)
	v_div_fixup_f32 v49, v15, v11, 1.0
	s_and_saveexec_b32 s42, s9
	s_cbranch_execz .LBB13_76
; %bb.59:                               ;   in Loop: Header=BB13_6 Depth=1
	global_load_b64 v[15:16], v34, s[52:53] offset:40
	ds_load_b32 v11, v34 offset:4096
	s_mov_b32 s12, -1
	s_waitcnt lgkmcnt(0)
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v11
	s_cbranch_vccz .LBB13_61
; %bb.60:                               ;   in Loop: Header=BB13_6 Depth=1
	s_lshl_b32 s12, s44, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s13, s12, 31
	s_lshl_b64 s[12:13], s[12:13], 2
	s_waitcnt vmcnt(0)
	v_add_co_u32 v30, vcc_lo, v15, s12
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v31, null, s13, v16, vcc_lo
	s_mov_b32 s12, 0
	flat_store_b64 v[30:31], v[33:34]
	ds_store_b32 v34, v33 offset:5124
.LBB13_61:                              ;   in Loop: Header=BB13_6 Depth=1
	v_mov_b32_e32 v11, 0
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccnz .LBB13_75
; %bb.62:                               ;   in Loop: Header=BB13_6 Depth=1
	s_ashr_i32 s45, s44, 31
	v_mul_f32_e32 v12, v12, v50
	s_lshl_b64 s[52:53], s[44:45], 2
	s_lshl_b64 s[12:13], s[44:45], 1
	v_add_co_u32 v25, vcc_lo, v25, s52
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v26, null, s53, v26, vcc_lo
	s_add_u32 s50, s20, s50
	s_addc_u32 s51, s21, s51
	global_load_b32 v11, v34, s[50:51]
	flat_load_b32 v30, v[25:26]
	global_load_b32 v53, v34, s[46:47] offset:72
	v_add_co_u32 v27, vcc_lo, v27, s12
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v28, null, s13, v28, vcc_lo
	ds_load_2addr_stride64_b32 v[31:32], v34 offset1:4
	v_sub_f32_e32 v54, 1.0, v22
	flat_load_u16 v52, v[27:28]
	s_waitcnt lgkmcnt(1)
	v_mul_f32_e32 v55, v49, v31
	v_max_f32_e32 v31, v38, v38
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_3) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v38, v54, v55
	s_waitcnt vmcnt(3)
	v_fmac_f32_e32 v54, v22, v11
	s_waitcnt vmcnt(2)
	v_fmac_f32_e32 v38, v22, v30
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v11, v54, v31
	v_div_scale_f32 v22, null, v11, v11, v38
	v_div_scale_f32 v56, vcc_lo, v38, v11, v38
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v54, v22
	s_waitcnt_depctr 0xfff
	v_fma_f32 v30, -v22, v54, 1.0
	v_fmac_f32_e32 v54, v30, v54
	ds_load_2addr_stride64_b32 v[30:31], v34 offset0:8 offset1:12
	v_mul_f32_e32 v57, v56, v54
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v58, -v22, v57, v56
	v_fmac_f32_e32 v57, v58, v54
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_2)
	v_fma_f32 v22, -v22, v57, v56
	s_waitcnt vmcnt(1) lgkmcnt(0)
	v_fmac_f32_e32 v53, v49, v30
	v_div_fmas_f32 v22, v22, v54, v57
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_max_f32_e32 v30, 0, v53
	v_div_fixup_f32 v11, v22, v11, v38
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_mul_f32_e32 v22, 0x4f800000, v30
	v_cmp_gt_f32_e32 vcc_lo, 0xf800000, v30
	v_dual_add_f32 v11, v24, v11 :: v_dual_cndmask_b32 v22, v30, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_add_f32_e32 v30, v37, v11
	v_sqrt_f32_e32 v53, v22
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_div_scale_f32 v54, null, v30, v30, v55
	v_rcp_f32_e32 v56, v54
	s_waitcnt_depctr 0xfff
	v_add_nc_u32_e32 v57, -1, v53
	v_add_nc_u32_e32 v58, 1, v53
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_fma_f32 v59, -v57, v53, v22
	v_fma_f32 v60, -v58, v53, v22
	v_fma_f32 v61, -v54, v56, 1.0
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_cmp_ge_f32_e64 s12, 0, v59
	v_cmp_lt_f32_e64 s13, 0, v60
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fmac_f32_e32 v56, v61, v56
	v_cndmask_b32_e64 v53, v53, v57, s12
	v_div_scale_f32 v57, s12, v55, v30, v55
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_cndmask_b32_e64 v53, v53, v58, s13
	v_mul_f32_e32 v59, 0x37800000, v53
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_2)
	v_cndmask_b32_e32 v53, v53, v59, vcc_lo
	v_cmp_class_f32_e64 vcc_lo, v22, 0x260
	v_cndmask_b32_e32 v22, v53, v22, vcc_lo
	s_mov_b32 vcc_lo, s12
	s_mov_b32 s12, exec_lo
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v12, v22, v12
	v_dual_mul_f32 v12, v9, v12 :: v_dual_mov_b32 v9, 1.0
	v_mul_f32_e32 v58, v57, v56
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v60, -v54, v58, v57
	v_fmac_f32_e32 v58, v60, v56
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fma_f32 v50, -v54, v58, v57
	v_div_fmas_f32 v22, v50, v56, v58
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_div_fixup_f32 v22, v22, v30, v55
	v_mul_f32_e32 v30, v12, v12
	v_cmpx_nle_f32_e32 v22, v30
	s_cbranch_execz .LBB13_64
; %bb.63:                               ;   in Loop: Header=BB13_6 Depth=1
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
.LBB13_64:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_mul_f32_e32 v30, v49, v32
	v_dual_sub_f32 v12, 1.0, v23 :: v_dual_max_f32 v37, v24, v24
	s_waitcnt vmcnt(0)
	v_dual_max_f32 v11, v11, v11 :: v_dual_lshlrev_b32 v32, 16, v52
	v_dual_max_f32 v9, v9, v9 :: v_dual_max_f32 v10, v10, v10
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_mul_f32_e32 v22, v12, v30
	v_dual_add_f32 v12, v24, v38 :: v_dual_max_f32 v11, 0, v11
	v_mul_f32_e32 v31, v49, v31
	s_lshl_b32 s50, s44, 1
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_fmac_f32_e32 v22, v23, v32
	v_max_f32_e32 v12, v12, v37
	s_ashr_i32 s51, s50, 31
	v_cmp_gt_f32_e64 s12, v31, v13
	s_delay_alu instid0(VALU_DEP_3) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_f32_e32 v23, v24, v22
	v_div_scale_f32 v24, null, v12, v12, v23
	v_div_scale_f32 v50, vcc_lo, v23, v12, v23
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_2) | instid1(VALU_DEP_1)
	v_rcp_f32_e32 v32, v24
	s_waitcnt_depctr 0xfff
	v_fma_f32 v37, -v24, v32, 1.0
	v_fmac_f32_e32 v32, v37, v32
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v37, v50, v32
	v_fma_f32 v52, -v24, v37, v50
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v37, v52, v32
	v_fma_f32 v24, -v24, v37, v50
	v_mul_f32_e32 v50, 0x4b800000, v11
	s_delay_alu instid0(VALU_DEP_2) | instskip(SKIP_4) | instid1(VALU_DEP_2)
	v_div_fmas_f32 v24, v24, v32, v37
	v_cmp_gt_f32_e32 vcc_lo, 0x800000, v11
	ds_load_b32 v32, v34 offset:5136
	v_cndmask_b32_e32 v11, v11, v50, vcc_lo
	v_div_fixup_f32 v12, v24, v12, v23
	v_rsq_f32_e32 v11, v11
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_gt_f32_e64 s13, v12, v14
	s_and_b32 s12, s12, s13
	v_cndmask_b32_e64 v12, 1.0, 0.5, s12
	v_min_f32_e32 v13, v9, v10
	s_waitcnt_depctr 0xfff
	v_mul_f32_e32 v23, 0x45800000, v11
	s_lshl_b64 s[12:13], s[50:51], 2
	s_waitcnt lgkmcnt(0)
	v_mul_f32_e32 v24, v12, v32
	v_add_co_u32 v9, s12, v15, s12
	v_and_b32_e32 v14, 0x7f800000, v22
	v_add_co_ci_u32_e64 v10, null, s13, v16, s12
	s_delay_alu instid0(VALU_DEP_4)
	v_dual_cndmask_b32 v12, v11, v23 :: v_dual_mul_f32 v11, v13, v24
	v_readfirstlane_b32 s12, v30
	s_mov_b32 s13, exec_lo
	flat_store_b64 v[9:10], v[11:12]
	flat_store_b32 v[25:26], v38
                                        ; implicit-def: $vgpr12
	v_cmpx_ne_u32_e32 0x7f800000, v14
	s_xor_b32 s13, exec_lo, s13
; %bb.65:                               ;   in Loop: Header=BB13_6 Depth=1
	v_bfe_u32 v12, v22, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v12, v22, v12, 0x7fff
                                        ; implicit-def: $vgpr22
; %bb.66:                               ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_saveexec_b32 s13, s13
; %bb.67:                               ;   in Loop: Header=BB13_6 Depth=1
	v_and_b32_e32 v12, 0xffff, v22
	v_or_b32_e32 v13, 0x10000, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v12
	v_cndmask_b32_e32 v12, v13, v22, vcc_lo
; %bb.68:                               ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	v_add_co_u32 v13, vcc_lo, v35, s52
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v14, null, s53, v36, vcc_lo
	s_and_not1_b32 vcc_lo, exec_lo, s40
	flat_store_d16_hi_b16 v[27:28], v12
	flat_store_b32 v[13:14], v51
	s_cbranch_vccnz .LBB13_74
; %bb.69:                               ;   in Loop: Header=BB13_6 Depth=1
	s_and_b32 s13, s12, 0x7f800000
	s_mov_b32 s45, -1
	s_cmp_eq_u32 s13, 0x7f800000
                                        ; implicit-def: $sgpr13
	s_cbranch_scc1 .LBB13_71
; %bb.70:                               ;   in Loop: Header=BB13_6 Depth=1
	s_bfe_u32 s13, s12, 0x10010
	s_mov_b32 s45, 0
	s_add_i32 s13, s12, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s13, 0x7fff
.LBB13_71:                              ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB13_73
; %bb.72:                               ;   in Loop: Header=BB13_6 Depth=1
	s_and_b32 s13, s12, 0xffff
	s_or_b32 s45, s12, 0x10000
	s_cmp_eq_u32 s13, 0
	s_cselect_b32 s13, s12, s45
.LBB13_73:                              ;   in Loop: Header=BB13_6 Depth=1
	s_add_i32 s50, s44, s41
	v_mov_b32_e32 v12, s13
	s_ashr_i32 s51, s50, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[50:51], s[50:51], 1
	s_add_u32 s12, s30, s50
	s_addc_u32 s13, s31, s51
	global_store_d16_hi_b16 v34, v12, s[12:13]
.LBB13_74:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_store_b32 v34, v11 offset:5124
	flat_load_b32 v11, v[9:10] offset:4
.LBB13_75:                              ;   in Loop: Header=BB13_6 Depth=1
	global_load_b32 v10, v34, s[46:47] offset:24
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b64 v34, v[10:11] offset:5128
.LBB13_76:                              ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s42
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v24, v34 offset:5124
	s_mov_b32 s12, -1
                                        ; implicit-def: $vgpr28
                                        ; implicit-def: $vgpr30
                                        ; implicit-def: $vgpr9_vgpr10_vgpr11_vgpr12_vgpr13_vgpr14_vgpr15_vgpr16
	s_waitcnt lgkmcnt(0)
	v_cmp_le_f32_e32 vcc_lo, 0, v24
	s_cbranch_vccnz .LBB13_79
; %bb.77:                               ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccz .LBB13_131
.LBB13_78:                              ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccz .LBB13_148
	s_branch .LBB13_171
.LBB13_79:                              ;   in Loop: Header=BB13_6 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v28, 0 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v30, 0 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v9, v1
	v_mov_b32_e32 v12, v4
	v_mov_b32_e32 v10, v2
	s_and_saveexec_b32 s42, s11
	s_cbranch_execz .LBB13_130
; %bb.80:                               ;   in Loop: Header=BB13_6 Depth=1
	ds_load_b64 v[22:23], v34 offset:5128
	v_dual_mov_b32 v28, 0 :: v_dual_add_nc_u32 v9, v0, v39
	v_mul_f32_e64 v21, v24, -v21
	v_dual_mov_b32 v31, v0 :: v_dual_mov_b32 v30, 0
	s_delay_alu instid0(VALU_DEP_3) | instskip(SKIP_3) | instid1(VALU_DEP_1)
	v_ashrrev_i32_e32 v10, 31, v9
	s_cmp_lt_u32 s48, 8
	s_mov_b32 s45, 0
	s_cselect_b32 s12, -1, 0
	v_lshlrev_b64 v[24:25], 1, v[9:10]
	v_lshlrev_b64 v[26:27], 2, v[9:10]
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_branch .LBB13_84
.LBB13_81:                              ;   in Loop: Header=BB13_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s49
	s_delay_alu instid0(VALU_DEP_1)
	v_and_b32_e32 v36, 0xffff0000, v36
.LBB13_82:                              ;   in Loop: Header=BB13_84 Depth=2
	s_mov_b32 m0, s48
	v_sub_f32_e32 v35, v35, v32
	v_movrels_b32_e32 v37, v9
	v_dual_mov_b32 v57, v16 :: v_dual_mov_b32 v56, v15
	v_dual_mov_b32 v51, v10 :: v_dual_mov_b32 v50, v9
	s_delay_alu instid0(VALU_DEP_3)
	v_fmac_f32_e32 v37, v36, v36
	v_fma_f32 v32, v32, v32, v30
	v_fma_f32 v35, v35, v35, v28
	v_dual_mov_b32 v55, v14 :: v_dual_mov_b32 v54, v13
	v_dual_mov_b32 v53, v12 :: v_dual_mov_b32 v52, v11
	v_movreld_b32_e32 v50, v37
	v_cndmask_b32_e64 v30, v32, v30, s10
	v_cndmask_b32_e64 v16, v16, v57, s12
	v_cndmask_b32_e64 v15, v15, v56, s12
	v_cndmask_b32_e64 v14, v14, v55, s12
	v_cndmask_b32_e64 v13, v13, v54, s12
	v_cndmask_b32_e64 v12, v12, v53, s12
	v_cndmask_b32_e64 v11, v11, v52, s12
	v_cndmask_b32_e64 v10, v10, v51, s12
	v_cndmask_b32_e64 v9, v9, v50, s12
	v_cndmask_b32_e64 v28, v35, v28, s10
.LBB13_83:                              ;   in Loop: Header=BB13_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s13
	v_add_nc_u32_e32 v31, 0x100, v31
	v_add_co_u32 v24, vcc_lo, 0x200, v24
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_3)
	v_add_co_ci_u32_e64 v25, null, 0, v25, vcc_lo
	v_cmp_ge_i32_e32 vcc_lo, v31, v29
	v_add_co_u32 v26, s13, 0x400, v26
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_add_co_ci_u32_e64 v27, null, 0, v27, s13
	s_or_b32 s45, vcc_lo, s45
	s_and_not1_b32 exec_lo, exec_lo, s45
	s_cbranch_execz .LBB13_129
.LBB13_84:                              ;   Parent Loop BB13_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v32, v39, v31
	s_mov_b32 s13, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s57, v32
	s_cbranch_execz .LBB13_83
; %bb.85:                               ;   in Loop: Header=BB13_84 Depth=2
	s_mov_b32 s51, -1
	s_mov_b32 s49, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s50, 0
                                        ; implicit-def: $vgpr35
	s_cbranch_scc0 .LBB13_101
; %bb.86:                               ;   in Loop: Header=BB13_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s51
	s_cbranch_vccnz .LBB13_104
.LBB13_87:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccz .LBB13_105
.LBB13_88:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_90
.LBB13_89:                              ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v35, vcc_lo, v19, v26
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v36, null, v20, v27, vcc_lo
	flat_load_b32 v35, v[35:36]
.LBB13_90:                              ;   in Loop: Header=BB13_84 Depth=2
	s_mov_b32 s51, -1
	s_mov_b32 s49, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s50, 0
                                        ; implicit-def: $vgpr32
	s_cbranch_scc0 .LBB13_106
; %bb.91:                               ;   in Loop: Header=BB13_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s51
	s_cbranch_vccnz .LBB13_109
.LBB13_92:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccz .LBB13_110
.LBB13_93:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_95
.LBB13_94:                              ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v36, vcc_lo, v17, v26
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v37, null, v18, v27, vcc_lo
	flat_load_b32 v32, v[36:37]
.LBB13_95:                              ;   in Loop: Header=BB13_84 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_max_f32_e32 v35, v35, v35
	s_mov_b32 s51, -1
	s_mov_b32 s49, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s50, 0
	v_maxmin_f32 v36, v35, v40, v48
	v_mul_f32_e32 v35, v22, v32
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v36, v23, v36
	v_fmac_f32_e32 v35, v21, v36
	s_cbranch_scc0 .LBB13_111
; %bb.96:                               ;   in Loop: Header=BB13_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s51
	s_cbranch_vccnz .LBB13_118
.LBB13_97:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccz .LBB13_119
.LBB13_98:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB13_120
.LBB13_99:                              ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_lt_i32 s58, 2
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc0 .LBB13_121
.LBB13_100:                             ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_82
	s_branch .LBB13_124
.LBB13_101:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s50, -1
                                        ; implicit-def: $vgpr35
	s_cbranch_scc0 .LBB13_103
; %bb.102:                              ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v35, vcc_lo, v19, v24
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v36, null, v20, v25, vcc_lo
	s_mov_b32 s50, 0
	flat_load_u16 v32, v[35:36]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v35, 16, v32
.LBB13_103:                             ;   in Loop: Header=BB13_84 Depth=2
	s_branch .LBB13_87
.LBB13_104:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s49, -1
	s_cselect_b32 s50, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB13_88
.LBB13_105:                             ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v35, vcc_lo, v19, v24
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v36, null, v20, v25, vcc_lo
	flat_load_u16 v32, v[35:36]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v35, v32
	s_cbranch_execz .LBB13_89
	s_branch .LBB13_90
.LBB13_106:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s50, -1
                                        ; implicit-def: $vgpr32
	s_cbranch_scc0 .LBB13_108
; %bb.107:                              ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v36, vcc_lo, v17, v24
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v37, null, v18, v25, vcc_lo
	s_mov_b32 s50, 0
	flat_load_u16 v32, v[36:37]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v32, 16, v32
.LBB13_108:                             ;   in Loop: Header=BB13_84 Depth=2
	s_branch .LBB13_92
.LBB13_109:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s49, -1
	s_cselect_b32 s50, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB13_93
.LBB13_110:                             ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v36, vcc_lo, v17, v24
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v37, null, v18, v25, vcc_lo
	flat_load_u16 v32, v[36:37]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v32, v32
	s_cbranch_execz .LBB13_94
	s_branch .LBB13_95
.LBB13_111:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s50, -1
	s_cbranch_scc0 .LBB13_117
; %bb.112:                              ;   in Loop: Header=BB13_84 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v35
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s50, vcc_lo
	s_xor_b32 s50, exec_lo, s50
; %bb.113:                              ;   in Loop: Header=BB13_84 Depth=2
	v_bfe_u32 v36, v35, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v35, v36, 0x7fff
; %bb.114:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_saveexec_b32 s50, s50
; %bb.115:                              ;   in Loop: Header=BB13_84 Depth=2
	v_and_b32_e32 v36, 0xffff, v35
	v_or_b32_e32 v37, 0x10000, v35
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v35, vcc_lo
; %bb.116:                              ;   in Loop: Header=BB13_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s50
	v_add_co_u32 v37, vcc_lo, v17, v24
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v38, null, v18, v25, vcc_lo
	s_mov_b32 s50, 0
	flat_store_d16_hi_b16 v[37:38], v36
.LBB13_117:                             ;   in Loop: Header=BB13_84 Depth=2
	s_branch .LBB13_97
.LBB13_118:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s49, -1
	s_cselect_b32 s50, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB13_98
.LBB13_119:                             ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v36, vcc_lo, v17, v24
	v_cvt_f16_f32_e32 v38, v35
	v_add_co_ci_u32_e64 v37, null, v18, v25, vcc_lo
	flat_store_b16 v[36:37], v38
	s_cbranch_execnz .LBB13_99
.LBB13_120:                             ;   in Loop: Header=BB13_84 Depth=2
	v_add_co_u32 v36, vcc_lo, v17, v26
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v37, null, v18, v27, vcc_lo
	flat_store_b32 v[36:37], v35
	s_cmp_lt_i32 s58, 2
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc1 .LBB13_100
.LBB13_121:                             ;   in Loop: Header=BB13_84 Depth=2
	v_mov_b32_e32 v36, v35
	s_cmp_eq_u32 s58, 2
	s_cbranch_scc0 .LBB13_123
; %bb.122:                              ;   in Loop: Header=BB13_84 Depth=2
	v_cvt_f16_f32_e32 v36, v35
	s_delay_alu instid0(VALU_DEP_1)
	v_cvt_f32_f16_e32 v36, v36
.LBB13_123:                             ;   in Loop: Header=BB13_84 Depth=2
	s_cbranch_execnz .LBB13_82
.LBB13_124:                             ;   in Loop: Header=BB13_84 Depth=2
	v_mov_b32_e32 v36, v35
	s_cmp_lg_u32 s58, 1
	s_cbranch_scc1 .LBB13_82
; %bb.125:                              ;   in Loop: Header=BB13_84 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v35
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s49, vcc_lo
	s_xor_b32 s49, exec_lo, s49
; %bb.126:                              ;   in Loop: Header=BB13_84 Depth=2
	v_bfe_u32 v36, v35, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v35, v36, 0x7fff
; %bb.127:                              ;   in Loop: Header=BB13_84 Depth=2
	s_and_not1_saveexec_b32 s49, s49
	s_cbranch_execz .LBB13_81
; %bb.128:                              ;   in Loop: Header=BB13_84 Depth=2
	v_and_b32_e32 v36, 0xffff, v35
	v_or_b32_e32 v37, 0x10000, v35
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v35, vcc_lo
	s_branch .LBB13_81
.LBB13_129:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s45
.LBB13_130:                             ;   in Loop: Header=BB13_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s42
	s_cbranch_execnz .LBB13_78
.LBB13_131:                             ;   in Loop: Header=BB13_6 Depth=1
	s_and_saveexec_b32 s12, s11
	s_cbranch_execz .LBB13_147
; %bb.132:                              ;   in Loop: Header=BB13_6 Depth=1
	v_add_nc_u32_e32 v9, v0, v39
	s_cmp_lt_u32 s48, 8
	s_mov_b32 s13, 0
	s_cselect_b32 s42, -1, 0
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
	s_branch .LBB13_135
.LBB13_133:                             ;   in Loop: Header=BB13_135 Depth=2
	s_mov_b32 m0, s48
	v_movrels_b32_e32 v15, v1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v15, v14, v14
	v_movreld_b32_e32 v1, v15
.LBB13_134:                             ;   in Loop: Header=BB13_135 Depth=2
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
	s_cbranch_execz .LBB13_146
.LBB13_135:                             ;   Parent Loop BB13_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v14, v39, v13
	v_cmp_gt_i32_e32 vcc_lo, s57, v14
	s_and_b32 s45, s42, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s11, s45
	s_cbranch_execz .LBB13_134
; %bb.136:                              ;   in Loop: Header=BB13_135 Depth=2
	s_mov_b32 s50, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB13_140
; %bb.137:                              ;   in Loop: Header=BB13_135 Depth=2
	s_and_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB13_143
.LBB13_138:                             ;   in Loop: Header=BB13_135 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB13_144
.LBB13_139:                             ;   in Loop: Header=BB13_135 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB13_133
	s_branch .LBB13_145
.LBB13_140:                             ;   in Loop: Header=BB13_135 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB13_142
; %bb.141:                              ;   in Loop: Header=BB13_135 Depth=2
	flat_load_u16 v14, v[9:10]
	s_mov_b32 s49, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v14, 16, v14
.LBB13_142:                             ;   in Loop: Header=BB13_135 Depth=2
	s_branch .LBB13_138
.LBB13_143:                             ;   in Loop: Header=BB13_135 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB13_139
.LBB13_144:                             ;   in Loop: Header=BB13_135 Depth=2
	flat_load_u16 v14, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v14, v14
	s_cbranch_execnz .LBB13_133
.LBB13_145:                             ;   in Loop: Header=BB13_135 Depth=2
	flat_load_b32 v14, v[11:12]
	s_branch .LBB13_133
.LBB13_146:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
.LBB13_147:                             ;   in Loop: Header=BB13_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s12
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v30, 0 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v9, v1
	v_mov_b32_e32 v10, v2
	v_mov_b32_e32 v28, 0
	s_and_not1_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB13_171
.LBB13_148:                             ;   in Loop: Header=BB13_6 Depth=1
	ds_store_2addr_stride64_b32 v41, v28, v30 offset1:4
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB13_150
; %bb.149:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v41 offset1:2
	ds_load_b32 v3, v42 offset:512
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_150:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s3
	s_cbranch_execz .LBB13_152
; %bb.151:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_b32 v3, v42 offset:256
	ds_load_2addr_stride64_b32 v[1:2], v41 offset1:1
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_152:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s4
	s_cbranch_execz .LBB13_154
; %bb.153:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:32
	ds_load_b32 v3, v42 offset:128
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_154:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s5
	s_cbranch_execz .LBB13_156
; %bb.155:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:16
	ds_load_b32 v3, v42 offset:64
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_156:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s6
	s_cbranch_execz .LBB13_158
; %bb.157:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:8
	ds_load_b32 v3, v42 offset:32
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_158:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s7
	s_cbranch_execz .LBB13_160
; %bb.159:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:4
	ds_load_b32 v3, v42 offset:16
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_160:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s8
	s_cbranch_execz .LBB13_162
; %bb.161:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:2
	ds_load_b32 v3, v42 offset:8
	ds_load_b32 v4, v41 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v41, v1, v2 offset1:4
.LBB13_162:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s9
	s_cbranch_execz .LBB13_164
; %bb.163:                              ;   in Loop: Header=BB13_6 Depth=1
	ds_load_b32 v3, v34 offset:4
	ds_load_2addr_stride64_b32 v[1:2], v41 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v3, v1
	ds_store_b32 v41, v1
	ds_load_b32 v1, v34 offset:1028
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v41, v1 offset:1024
.LBB13_164:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s9
	s_cbranch_execz .LBB13_170
; %bb.165:                              ;   in Loop: Header=BB13_6 Depth=1
	global_load_b32 v3, v34, s[46:47] offset:72
	ds_load_2addr_stride64_b32 v[1:2], v34 offset1:4
	s_mov_b32 s42, -1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_fma_f32 v2, v49, v2, v3
	v_max_f32_e32 v3, v3, v3
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_dual_mul_f32 v1, v49, v1 :: v_dual_max_f32 v2, v2, v3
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
	s_cbranch_vccnz .LBB13_167
; %bb.166:                              ;   in Loop: Header=BB13_6 Depth=1
	s_bfe_u32 s11, s13, 0x10010
	s_mov_b32 s42, 0
	s_add_i32 s11, s13, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s11, 0x7fff
.LBB13_167:                             ;   in Loop: Header=BB13_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB13_169
; %bb.168:                              ;   in Loop: Header=BB13_6 Depth=1
	s_and_b32 s11, s13, 0xffff
	s_or_b32 s42, s13, 0x10000
	s_cmp_eq_u32 s11, 0
	s_cselect_b32 s11, s13, s42
.LBB13_169:                             ;   in Loop: Header=BB13_6 Depth=1
	s_ashr_i32 s45, s44, 31
	v_mov_b32_e32 v1, s11
	s_lshl_b64 s[46:47], s[44:45], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s46, s30, s46
	s_addc_u32 s47, s31, s47
	global_store_d16_hi_b16 v34, v1, s[46:47]
.LBB13_170:                             ;   in Loop: Header=BB13_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
.LBB13_171:                             ;   in Loop: Header=BB13_6 Depth=1
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_add_i32 s44, s44, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s44, s41
	s_cbranch_scc1 .LBB13_175
.LBB13_172:                             ;   in Loop: Header=BB13_6 Depth=1
	v_dual_mov_b32 v1, v9 :: v_dual_mov_b32 v2, v10
	v_dual_mov_b32 v3, v11 :: v_dual_mov_b32 v4, v12
	v_dual_mov_b32 v5, v13 :: v_dual_mov_b32 v6, v14
	v_dual_mov_b32 v7, v15 :: v_dual_mov_b32 v8, v16
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s42, s43
	s_cbranch_vccz .LBB13_3
	s_branch .LBB13_6
.LBB13_173:
	s_cbranch_execnz .LBB13_198
	s_branch .LBB13_201
.LBB13_174:
	v_mov_b32_e32 v9, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v10, v9
	v_mov_b32_e32 v11, v9
	v_mov_b32_e32 v12, v9
	v_mov_b32_e32 v13, v9
	v_mov_b32_e32 v14, v9
	v_mov_b32_e32 v15, v9
	v_mov_b32_e32 v16, v9
.LBB13_175:
	s_load_b64 s[8:9], s[0:1], 0x60
	v_cmp_gt_u32_e64 s0, 64, v0
	v_cmp_gt_u32_e64 s1, 32, v0
	v_cmp_gt_u32_e64 s2, 16, v0
	v_cmp_gt_u32_e64 s3, 8, v0
	v_cmp_gt_u32_e64 s4, 4, v0
	v_cmp_gt_u32_e64 s5, 2, v0
	v_cmp_eq_u32_e64 s6, 0, v0
	v_mov_b32_e32 v3, 0
	s_mov_b32 s12, 0
	v_cmp_gt_u32_e32 vcc_lo, 0x80, v0
	s_branch .LBB13_177
.LBB13_176:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	s_add_i32 s12, s12, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lg_u32 s12, 8
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc0 .LBB13_197
.LBB13_177:                             ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB13_196 Depth 2
	s_mov_b32 m0, s12
	v_movrels_b32_e32 v1, v9
	ds_store_b32 v41, v1
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB13_179
; %bb.178:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v41 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_179:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB13_181
; %bb.180:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v41 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_181:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB13_183
; %bb.182:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_183:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB13_185
; %bb.184:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_185:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB13_187
; %bb.186:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_187:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB13_189
; %bb.188:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_189:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB13_191
; %bb.190:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_2addr_b32 v[1:2], v41 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v41, v1
.LBB13_191:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB13_193
; %bb.192:                              ;   in Loop: Header=BB13_177 Depth=1
	ds_load_b32 v1, v3 offset:4
	ds_load_b32 v2, v41
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v41, v1
.LBB13_193:                             ;   in Loop: Header=BB13_177 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v1, v3
	s_waitcnt lgkmcnt(0)
	v_cmp_neq_f32_e64 s7, 0, v1
	s_and_b32 s7, s6, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s13, s7
	s_cbranch_execz .LBB13_176
; %bb.194:                              ;   in Loop: Header=BB13_177 Depth=1
	s_mov_b32 s14, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v2, s14, 0
	v_cmp_eq_u32_e64 s7, 0, v2
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB13_176
; %bb.195:                              ;   in Loop: Header=BB13_177 Depth=1
	s_mul_i32 s7, s12, s34
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s10, s7, s15
	s_ashr_i32 s11, s10, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[10:11], 2
	s_add_u32 s10, s8, s10
	s_addc_u32 s11, s9, s11
	s_bcnt1_i32_b32 s7, s14
	global_load_b32 v2, v3, s[10:11]
	v_cvt_f32_ubyte0_e32 v4, s7
	s_mov_b32 s14, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v4, v1, v4
.LBB13_196:                             ;   Parent Loop BB13_177 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v1, v2, v4
	global_atomic_cmpswap_b32 v1, v3, v[1:2], s[10:11] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v1, v2
	v_mov_b32_e32 v2, v1
	s_or_b32 s14, s7, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s14
	s_cbranch_execnz .LBB13_196
	s_branch .LBB13_176
.LBB13_197:
	s_branch .LBB13_201
.LBB13_198:
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_cmp_gt_i32 s35, 0
	s_cselect_b32 s0, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_and_b32 s0, vcc_lo, s0
	s_and_saveexec_b32 s1, s0
	s_cbranch_execz .LBB13_201
; %bb.199:
	v_mov_b32_e32 v0, 0
	.p2align	6
.LBB13_200:                             ; =>This Inner Loop Header: Depth=1
	global_load_b32 v1, v0, s[20:21]
	s_add_i32 s35, s35, -1
	s_add_u32 s20, s20, 4
	s_addc_u32 s21, s21, 0
	s_waitcnt vmcnt(0)
	global_store_b32 v0, v1, s[24:25]
	global_load_b32 v1, v0, s[22:23]
	s_add_u32 s24, s24, 4
	s_addc_u32 s25, s25, 0
	s_add_u32 s22, s22, 4
	s_addc_u32 s23, s23, 0
	s_waitcnt vmcnt(0)
	global_store_b32 v0, v1, s[26:27]
	s_add_u32 s26, s26, 4
	s_addc_u32 s27, s27, 0
	s_cmp_eq_u32 s35, 0
	s_cbranch_scc0 .LBB13_200
.LBB13_201:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
		.amdhsa_group_segment_fixed_size 5140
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
		.amdhsa_next_free_vgpr 63
		.amdhsa_next_free_sgpr 70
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
	.section	.text._Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,"axG",@progbits,_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,comdat
.Lfunc_end13:
	.size	_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii, .Lfunc_end13-_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
                                        ; -- End function
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.num_vgpr, 63
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.num_agpr, 0
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.numbered_sgpr, 70
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.private_seg_size, 0
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.uses_vcc, 1
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.uses_flat_scratch, 0
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_dyn_sized_stack, 0
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_recursion, 0
	.set _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 8680
; TotalNumSgprs: 72
; NumVgprs: 63
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 5140 bytes/workgroup (compile time only)
; SGPRBlocks: 8
; VGPRBlocks: 7
; NumSGPRsForWavesPerEU: 72
; NumVGPRsForWavesPerEU: 63
; Occupancy: 16
; WaveLimiterHint : 1
; COMPUTE_PGM_RSRC2:SCRATCH_EN: 0
; COMPUTE_PGM_RSRC2:USER_SGPR: 15
; COMPUTE_PGM_RSRC2:TRAP_HANDLER: 0
; COMPUTE_PGM_RSRC2:TGID_X_EN: 1
; COMPUTE_PGM_RSRC2:TGID_Y_EN: 0
; COMPUTE_PGM_RSRC2:TGID_Z_EN: 0
; COMPUTE_PGM_RSRC2:TIDIG_COMP_CNT: 0
	.section	.text._Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,"axG",@progbits,_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,comdat
	.protected	_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii ; -- Begin function _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
	.globl	_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
	.p2align	8
	.type	_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,@function
_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii: ; @_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
; %bb.0:
	s_getpc_b64 s[2:3]
	s_add_u32 s2, s2, g_blapo_gfinite@rel32@lo+4
	s_addc_u32 s3, s3, g_blapo_gfinite@rel32@hi+12
	s_load_b32 s2, s[2:3], 0x0
	s_clause 0x1
	s_load_b512 s[16:31], s[0:1], 0x18
	s_load_b64 s[34:35], s[0:1], 0x68
	s_waitcnt lgkmcnt(0)
	s_cmp_lg_u32 s2, 0
	s_cbranch_scc0 .LBB14_153
; %bb.1:
	s_load_b64 s[40:41], s[0:1], 0x58
	v_cmp_gt_u32_e64 s2, 0x80, v0
	v_cmp_gt_u32_e64 s3, 64, v0
	v_cmp_gt_u32_e64 s4, 32, v0
	v_cmp_gt_u32_e64 s5, 16, v0
	v_cmp_gt_u32_e64 s6, 8, v0
	v_cmp_gt_u32_e64 s7, 4, v0
	v_cmp_gt_u32_e64 s8, 2, v0
	s_mov_b32 s43, 0
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s15, s41
	s_cbranch_scc1 .LBB14_154
; %bb.2:
	s_clause 0x2
	s_load_b32 s54, s[0:1], 0x10
	s_load_b128 s[36:39], s[0:1], 0x0
	s_load_b32 s14, s[0:1], 0x70
	v_dual_mov_b32 v34, 0 :: v_dual_lshlrev_b32 v41, 2, v0
	v_cmp_eq_u32_e64 s9, 0, v0
	v_add_nc_u32_e64 v42, 0x9400, 0
	v_mov_b32_e32 v33, -1.0
	s_delay_alu instid0(VALU_DEP_4) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_or_b32_e32 v43, 0x8000, v41
	v_dual_mov_b32 v1, v34 :: v_dual_add_nc_u32 v44, 0x8400, v41
	v_mov_b32_e32 v2, v34
	v_dual_mov_b32 v3, v34 :: v_dual_add_nc_u32 v46, 0x800, v43
	v_dual_mov_b32 v4, v34 :: v_dual_add_nc_u32 v47, 0xc00, v43
	v_dual_mov_b32 v5, v34 :: v_dual_add_nc_u32 v48, 0x1000, v43
	v_mov_b32_e32 v6, v34
	v_mov_b32_e32 v7, v34
	s_waitcnt lgkmcnt(0)
	s_cmp_gt_i32 s54, 1
	v_mov_b32_e32 v8, v34
	s_cselect_b32 s33, -1, 0
	s_add_i32 s54, s54, -1
	s_cmp_eq_u32 s40, 0
	v_add_nc_u32_e32 v45, 0x400, v43
	s_cselect_b32 s10, -1, 0
	s_cmp_lg_u32 s40, 0
	s_mov_b32 s44, s15
	s_cselect_b32 s40, -1, 0
	s_add_u32 s55, s38, 16
	s_addc_u32 s56, s39, 0
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s42, s43
	s_cbranch_vccnz .LBB14_6
.LBB14_3:
	s_mov_b32 s11, 0
	s_mov_b32 s12, s54
.LBB14_4:                               ; =>This Inner Loop Header: Depth=1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s13, s11, s12
	s_add_i32 s13, s13, 1
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshr_b32 s13, s13, 1
	s_mul_i32 s42, s13, 6
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[46:47], s[42:43], 2
	s_add_u32 s46, s55, s46
	s_addc_u32 s47, s56, s47
	s_add_i32 s45, s13, -1
	global_load_b32 v9, v34, s[46:47]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s42, v9
	s_cmp_gt_i32 s42, s44
	s_cselect_b32 s12, s45, s12
	s_cselect_b32 s11, s11, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lt_i32 s11, s12
	s_cbranch_scc1 .LBB14_4
; %bb.5:
	s_mul_i32 s42, s11, 6
.LBB14_6:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB14_19 Depth 2
                                        ;     Child Loop BB14_84 Depth 2
                                        ;     Child Loop BB14_115 Depth 2
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[12:13], s[42:43], 2
	s_add_u32 s12, s38, s12
	s_addc_u32 s13, s39, s13
	global_load_b96 v[27:29], v34, s[12:13]
	s_waitcnt vmcnt(0)
	v_cmp_lt_i32_e32 vcc_lo, 0x1000, v29
	v_readfirstlane_b32 s57, v27
	v_readfirstlane_b32 s58, v28
	s_cbranch_vccnz .LBB14_40
; %bb.7:                                ;   in Loop: Header=BB14_6 Depth=1
	global_load_b64 v[39:40], v34, s[12:13] offset:16
	s_lshl_b64 s[12:13], s[42:43], 3
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s52, s36, s12
	s_addc_u32 s53, s37, s13
	s_clause 0x2
	global_load_b128 v[17:20], v34, s[52:53]
	global_load_b64 v[35:36], v34, s[52:53] offset:32
	global_load_b128 v[25:28], v34, s[52:53] offset:16
	s_waitcnt vmcnt(3)
	v_readfirstlane_b32 s48, v40
	s_mul_i32 s12, s48, 24
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_ashr_i32 s13, s12, 31
	s_lshl_b64 s[12:13], s[12:13], 2
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s46, s16, s12
	s_addc_u32 s47, s17, s13
	s_ashr_i32 s49, s48, 31
	s_clause 0x1
	global_load_b64 v[37:38], v34, s[46:47] offset:16
	global_load_b128 v[21:24], v34, s[46:47]
	s_lshl_b64 s[50:51], s[48:49], 2
	s_clause 0x1
	global_load_b128 v[13:16], v34, s[46:47] offset:44
	global_load_b128 v[9:12], v34, s[46:47] offset:28
	s_add_u32 s12, s18, s50
	s_addc_u32 s13, s19, s51
	s_clause 0x1
	global_load_b96 v[30:32], v34, s[46:47] offset:60
	global_load_b32 v40, v34, s[12:13]
	s_and_saveexec_b32 s13, s9
	s_cbranch_execz .LBB14_15
; %bb.8:                                ;   in Loop: Header=BB14_6 Depth=1
	s_ashr_i32 s45, s44, 31
	s_delay_alu instid0(SALU_CYCLE_1)
	s_lshl_b64 s[60:61], s[44:45], 2
	s_lshl_b64 s[62:63], s[44:45], 1
	s_add_u32 s64, s20, s50
	s_addc_u32 s65, s21, s51
	s_add_u32 s66, s22, s50
	s_addc_u32 s67, s23, s51
	s_waitcnt vmcnt(6)
	v_add_co_u32 v49, vcc_lo, v25, s60
	s_add_u32 s68, s28, s50
	s_addc_u32 s69, s29, s51
	v_add_co_ci_u32_e64 v50, null, s61, v26, vcc_lo
	v_add_co_u32 v54, vcc_lo, v27, s62
	global_load_b32 v58, v34, s[68:69]
	v_add_co_ci_u32_e64 v55, null, s63, v28, vcc_lo
	v_add_co_u32 v56, vcc_lo, v35, s60
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v57, null, s61, v36, vcc_lo
	s_clause 0x1
	global_load_b32 v53, v34, s[64:65]
	global_load_b32 v52, v34, s[66:67]
	flat_load_b32 v50, v[49:50]
	flat_load_u16 v51, v[54:55]
	flat_load_b32 v49, v[56:57]
	s_waitcnt vmcnt(5)
	v_cmp_ne_u32_e32 vcc_lo, s44, v58
	s_cbranch_vccnz .LBB14_10
; %bb.9:                                ;   in Loop: Header=BB14_6 Depth=1
	v_dual_sub_f32 v54, 1.0, v22 :: v_dual_sub_f32 v55, 1.0, v23
	s_add_u32 s60, s26, s50
	s_addc_u32 s61, s27, s51
	s_add_u32 s62, s24, s50
	s_waitcnt vmcnt(3)
	v_dual_fmac_f32 v54, v22, v53 :: v_dual_fmac_f32 v55, v23, v52
	s_addc_u32 s63, s25, s51
	s_clause 0x1
	global_store_b32 v34, v54, s[62:63]
	global_store_b32 v34, v55, s[60:61]
.LBB14_10:                              ;   in Loop: Header=BB14_6 Depth=1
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
; %bb.11:                               ;   in Loop: Header=BB14_6 Depth=1
	v_sub_f32_e32 v31, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v30, v31, v30
	v_max_f32_e32 v31, v49, v30
                                        ; implicit-def: $vgpr30
                                        ; implicit-def: $vgpr49
; %bb.12:                               ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_saveexec_b32 s11, s11
; %bb.13:                               ;   in Loop: Header=BB14_6 Depth=1
	v_add_f32_e32 v15, 1.0, v15
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mul_f32_e32 v15, v15, v30
	v_min_f32_e32 v31, v49, v15
; %bb.14:                               ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_max_f32_e32 v15, v31, v31
	v_maxmin_f32 v11, v15, v11, v16
	ds_store_2addr_b32 v42, v11, v32 offset1:4
.LBB14_15:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v49, v34 offset:37888
	v_sub_nc_u32_e32 v11, s44, v39
	v_cmp_lt_i32_e64 s11, v0, v29
	v_dual_mov_b32 v39, 0 :: v_dual_mov_b32 v52, 0
	v_mov_b32_e32 v50, 0
	s_delay_alu instid0(VALU_DEP_4)
	v_mul_lo_u32 v32, v29, v11
	v_mov_b32_e32 v11, 0
	v_mov_b32_e32 v51, 0
	s_and_saveexec_b32 s13, s11
	s_cbranch_execz .LBB14_42
; %bb.16:                               ;   in Loop: Header=BB14_6 Depth=1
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
	s_mov_b32 s42, 0
	s_branch .LBB14_19
.LBB14_17:                              ;   in Loop: Header=BB14_19 Depth=2
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_2) | instid1(VALU_DEP_3)
	v_dual_max_f32 v59, v57, v57 :: v_dual_and_b32 v60, 0x7fffffff, v58
	v_cmp_gt_f32_e64 s45, |v57|, v49
	v_dual_fmac_f32 v39, v57, v57 :: v_dual_fmac_f32 v50, v58, v58
	v_maxmin_f32 v59, v59, v53, v54
	s_delay_alu instid0(VALU_DEP_4) | instskip(NEXT) | instid1(VALU_DEP_4)
	v_cmp_lg_f32_e32 vcc_lo, 0x7f800000, v60
	v_cndmask_b32_e64 v61, 0, 1.0, s45
	v_cmp_class_f32_e64 s45, v57, 0x1f8
	v_add_f32_e32 v57, 1.0, v52
	ds_store_2addr_stride64_b32 v55, v59, v58 offset1:64
	v_add_f32_e32 v51, v51, v61
	s_and_b32 vcc_lo, s45, vcc_lo
	v_dual_fmac_f32 v11, v59, v59 :: v_dual_cndmask_b32 v52, v57, v52
.LBB14_18:                              ;   in Loop: Header=BB14_19 Depth=2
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
	s_or_b32 s42, vcc_lo, s42
	s_and_not1_b32 exec_lo, exec_lo, s42
	s_cbranch_execz .LBB14_41
.LBB14_19:                              ;   Parent Loop BB14_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v57, v32, v56
	s_mov_b32 s12, exec_lo
	v_cmpx_gt_i32_e64 s57, v57
	s_cbranch_execz .LBB14_18
; %bb.20:                               ;   in Loop: Header=BB14_19 Depth=2
	s_mov_b32 s59, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr57
	s_cbranch_scc0 .LBB14_29
; %bb.21:                               ;   in Loop: Header=BB14_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s59
	s_cbranch_vccnz .LBB14_32
.LBB14_22:                              ;   in Loop: Header=BB14_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB14_33
.LBB14_23:                              ;   in Loop: Header=BB14_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB14_25
.LBB14_24:                              ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v31, vcc_lo
	flat_load_b32 v57, v[57:58]
.LBB14_25:                              ;   in Loop: Header=BB14_19 Depth=2
	s_mov_b32 s59, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr58
	s_cbranch_scc0 .LBB14_34
; %bb.26:                               ;   in Loop: Header=BB14_19 Depth=2
	s_and_b32 vcc_lo, exec_lo, s59
	s_cbranch_vccnz .LBB14_37
.LBB14_27:                              ;   in Loop: Header=BB14_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB14_38
.LBB14_28:                              ;   in Loop: Header=BB14_19 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB14_17
	s_branch .LBB14_39
.LBB14_29:                              ;   in Loop: Header=BB14_19 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr57
	s_cbranch_scc0 .LBB14_31
; %bb.30:                               ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v16, vcc_lo
	s_mov_b32 s49, 0
	flat_load_u16 v57, v[57:58]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v57, 16, v57
.LBB14_31:                              ;   in Loop: Header=BB14_19 Depth=2
	s_branch .LBB14_22
.LBB14_32:                              ;   in Loop: Header=BB14_19 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB14_23
.LBB14_33:                              ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v57, vcc_lo, v19, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v58, null, v20, v16, vcc_lo
	flat_load_u16 v57, v[57:58]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v57, v57
	s_cbranch_execz .LBB14_24
	s_branch .LBB14_25
.LBB14_34:                              ;   in Loop: Header=BB14_19 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr58
	s_cbranch_scc0 .LBB14_36
; %bb.35:                               ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v16, vcc_lo
	s_mov_b32 s49, 0
	flat_load_u16 v58, v[58:59]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v58, 16, v58
.LBB14_36:                              ;   in Loop: Header=BB14_19 Depth=2
	s_branch .LBB14_27
.LBB14_37:                              ;   in Loop: Header=BB14_19 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB14_28
.LBB14_38:                              ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v15
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v16, vcc_lo
	flat_load_u16 v58, v[58:59]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v58, v58
	s_cbranch_execnz .LBB14_17
.LBB14_39:                              ;   in Loop: Header=BB14_19 Depth=2
	v_add_co_u32 v58, vcc_lo, v17, v30
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v59, null, v18, v31, vcc_lo
	flat_load_b32 v58, v[58:59]
	s_branch .LBB14_17
.LBB14_40:                              ;   in Loop: Header=BB14_6 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_add_i32 s44, s44, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s44, s41
	s_cbranch_scc0 .LBB14_152
	s_branch .LBB14_155
.LBB14_41:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s42
.LBB14_42:                              ;   in Loop: Header=BB14_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s13
	ds_store_2addr_stride64_b32 v43, v11, v39 offset1:4
	ds_store_2addr_stride64_b32 v43, v50, v51 offset0:8 offset1:12
	ds_store_b32 v43, v52 offset:4096
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s2
	s_cbranch_execz .LBB14_44
; %bb.43:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_44:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s3
	s_cbranch_execz .LBB14_46
; %bb.45:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_46:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s4
	s_cbranch_execz .LBB14_48
; %bb.47:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_48:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s5
	s_cbranch_execz .LBB14_50
; %bb.49:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_50:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s6
	s_cbranch_execz .LBB14_52
; %bb.51:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_52:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s7
	s_cbranch_execz .LBB14_54
; %bb.53:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_54:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s8
	s_cbranch_execz .LBB14_56
; %bb.55:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_56:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s9
	s_cbranch_execz .LBB14_58
; %bb.57:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_58:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_sub_nc_u32_e32 v11, s57, v32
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
	s_and_saveexec_b32 s42, s9
	s_cbranch_execz .LBB14_76
; %bb.59:                               ;   in Loop: Header=BB14_6 Depth=1
	global_load_b64 v[15:16], v34, s[52:53] offset:40
	ds_load_b32 v11, v34 offset:36864
	s_mov_b32 s12, -1
	s_waitcnt lgkmcnt(0)
	v_cmp_ngt_f32_e32 vcc_lo, 0.5, v11
	s_cbranch_vccz .LBB14_61
; %bb.60:                               ;   in Loop: Header=BB14_6 Depth=1
	s_lshl_b32 s12, s44, 1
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
.LBB14_61:                              ;   in Loop: Header=BB14_6 Depth=1
	v_mov_b32_e32 v11, 0
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccnz .LBB14_75
; %bb.62:                               ;   in Loop: Header=BB14_6 Depth=1
	s_ashr_i32 s45, s44, 31
	v_mul_f32_e32 v12, v12, v40
	s_lshl_b64 s[52:53], s[44:45], 2
	s_lshl_b64 s[12:13], s[44:45], 1
	v_add_co_u32 v19, vcc_lo, v25, s52
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v20, null, s53, v26, vcc_lo
	s_add_u32 s50, s20, s50
	s_addc_u32 s51, s21, s51
	global_load_b32 v11, v34, s[50:51]
	flat_load_b32 v51, v[19:20]
	global_load_b32 v52, v34, s[46:47] offset:72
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
	s_cbranch_execz .LBB14_64
; %bb.63:                               ;   in Loop: Header=BB14_6 Depth=1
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
.LBB14_64:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
	v_mul_f32_e32 v27, v39, v31
	s_waitcnt vmcnt(0)
	v_dual_sub_f32 v12, 1.0, v23 :: v_dual_lshlrev_b32 v31, 16, v50
	v_dual_max_f32 v11, v11, v11 :: v_dual_max_f32 v10, v10, v10
	s_lshl_b32 s50, s44, 1
	v_mul_f32_e32 v28, v39, v28
	s_ashr_i32 s51, s50, 31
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
	s_lshl_b64 s[12:13], s[50:51], 2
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
; %bb.65:                               ;   in Loop: Header=BB14_6 Depth=1
	v_bfe_u32 v12, v22, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v12, v22, v12, 0x7fff
                                        ; implicit-def: $vgpr22
; %bb.66:                               ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_saveexec_b32 s13, s13
; %bb.67:                               ;   in Loop: Header=BB14_6 Depth=1
	v_and_b32_e32 v12, 0xffff, v22
	v_or_b32_e32 v13, 0x10000, v22
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v12
	v_cndmask_b32_e32 v12, v13, v22, vcc_lo
; %bb.68:                               ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	v_add_co_u32 v13, vcc_lo, v35, s52
	s_delay_alu instid0(VALU_DEP_1)
	v_add_co_ci_u32_e64 v14, null, s53, v36, vcc_lo
	s_and_not1_b32 vcc_lo, exec_lo, s40
	flat_store_d16_hi_b16 v[25:26], v12
	flat_store_b32 v[13:14], v49
	s_cbranch_vccnz .LBB14_74
; %bb.69:                               ;   in Loop: Header=BB14_6 Depth=1
	s_and_b32 s13, s12, 0x7f800000
	s_mov_b32 s45, -1
	s_cmp_eq_u32 s13, 0x7f800000
                                        ; implicit-def: $sgpr13
	s_cbranch_scc1 .LBB14_71
; %bb.70:                               ;   in Loop: Header=BB14_6 Depth=1
	s_bfe_u32 s13, s12, 0x10010
	s_mov_b32 s45, 0
	s_add_i32 s13, s12, s13
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s13, 0x7fff
.LBB14_71:                              ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB14_73
; %bb.72:                               ;   in Loop: Header=BB14_6 Depth=1
	s_and_b32 s13, s12, 0xffff
	s_or_b32 s45, s12, 0x10000
	s_cmp_eq_u32 s13, 0
	s_cselect_b32 s13, s12, s45
.LBB14_73:                              ;   in Loop: Header=BB14_6 Depth=1
	s_add_i32 s50, s44, s41
	v_mov_b32_e32 v12, s13
	s_ashr_i32 s51, s50, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[50:51], s[50:51], 1
	s_add_u32 s12, s30, s50
	s_addc_u32 s13, s31, s51
	global_store_d16_hi_b16 v34, v12, s[12:13]
.LBB14_74:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_store_b32 v34, v11 offset:37892
	flat_load_b32 v11, v[9:10] offset:4
.LBB14_75:                              ;   in Loop: Header=BB14_6 Depth=1
	global_load_b32 v10, v34, s[46:47] offset:24
	s_waitcnt vmcnt(0) lgkmcnt(0)
	ds_store_b64 v34, v[10:11] offset:37896
.LBB14_76:                              ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s42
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
	s_cbranch_vccnz .LBB14_79
; %bb.77:                               ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s12
	s_cbranch_vccz .LBB14_111
.LBB14_78:                              ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccz .LBB14_128
	s_branch .LBB14_151
.LBB14_79:                              ;   in Loop: Header=BB14_6 Depth=1
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v27, 0 :: v_dual_mov_b32 v28, 0
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v9, v1
	s_and_saveexec_b32 s42, s11
	s_cbranch_execz .LBB14_110
; %bb.80:                               ;   in Loop: Header=BB14_6 Depth=1
	v_dual_mov_b32 v28, 0 :: v_dual_add_nc_u32 v9, v0, v32
	ds_load_b64 v[19:20], v34 offset:37896
	v_mul_f32_e64 v30, v22, -v21
	v_mov_b32_e32 v27, 0
	v_ashrrev_i32_e32 v10, 31, v9
	v_mov_b32_e32 v31, v41
	v_mov_b32_e32 v35, v0
	s_cmp_lt_u32 s48, 8
	s_mov_b32 s45, 0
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
	s_branch .LBB14_84
.LBB14_81:                              ;   in Loop: Header=BB14_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s49
	s_delay_alu instid0(VALU_DEP_1)
	v_and_b32_e32 v36, 0xffff0000, v36
.LBB14_82:                              ;   in Loop: Header=BB14_84 Depth=2
	s_mov_b32 m0, s48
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
.LBB14_83:                              ;   in Loop: Header=BB14_84 Depth=2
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
	s_or_b32 s45, vcc_lo, s45
	s_and_not1_b32 exec_lo, exec_lo, s45
	s_cbranch_execz .LBB14_109
.LBB14_84:                              ;   Parent Loop BB14_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	v_add_nc_u32_e32 v25, v32, v35
	s_mov_b32 s13, exec_lo
	s_delay_alu instid0(VALU_DEP_1)
	v_cmpx_gt_i32_e64 s57, v25
	s_cbranch_execz .LBB14_83
; %bb.85:                               ;   in Loop: Header=BB14_84 Depth=2
	ds_load_2addr_stride64_b32 v[25:26], v31 offset1:64
	s_mov_b32 s51, -1
	s_mov_b32 s49, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s50, 0
	s_waitcnt lgkmcnt(0)
	v_dual_mul_f32 v36, v20, v25 :: v_dual_mul_f32 v25, v19, v26
	s_delay_alu instid0(VALU_DEP_1)
	v_fmac_f32_e32 v25, v30, v36
	s_cbranch_scc0 .LBB14_91
; %bb.86:                               ;   in Loop: Header=BB14_84 Depth=2
	s_and_b32 vcc_lo, exec_lo, s51
	s_cbranch_vccnz .LBB14_98
.LBB14_87:                              ;   in Loop: Header=BB14_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccz .LBB14_99
.LBB14_88:                              ;   in Loop: Header=BB14_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB14_100
.LBB14_89:                              ;   in Loop: Header=BB14_84 Depth=2
	s_cmp_lt_i32 s58, 2
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc0 .LBB14_101
.LBB14_90:                              ;   in Loop: Header=BB14_84 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB14_82
	s_branch .LBB14_104
.LBB14_91:                              ;   in Loop: Header=BB14_84 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s50, -1
	s_cbranch_scc0 .LBB14_97
; %bb.92:                               ;   in Loop: Header=BB14_84 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v25
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s50, vcc_lo
	s_xor_b32 s50, exec_lo, s50
; %bb.93:                               ;   in Loop: Header=BB14_84 Depth=2
	v_bfe_u32 v36, v25, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v25, v36, 0x7fff
; %bb.94:                               ;   in Loop: Header=BB14_84 Depth=2
	s_and_not1_saveexec_b32 s50, s50
; %bb.95:                               ;   in Loop: Header=BB14_84 Depth=2
	v_and_b32_e32 v36, 0xffff, v25
	v_or_b32_e32 v37, 0x10000, v25
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v25, vcc_lo
; %bb.96:                               ;   in Loop: Header=BB14_84 Depth=2
	s_or_b32 exec_lo, exec_lo, s50
	s_mov_b32 s50, 0
	flat_store_d16_hi_b16 v[21:22], v36
.LBB14_97:                              ;   in Loop: Header=BB14_84 Depth=2
	s_branch .LBB14_87
.LBB14_98:                              ;   in Loop: Header=BB14_84 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s49, -1
	s_cselect_b32 s50, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB14_88
.LBB14_99:                              ;   in Loop: Header=BB14_84 Depth=2
	v_cvt_f16_f32_e32 v36, v25
	flat_store_b16 v[21:22], v36
	s_cbranch_execnz .LBB14_89
.LBB14_100:                             ;   in Loop: Header=BB14_84 Depth=2
	flat_store_b32 v[23:24], v25
	s_cmp_lt_i32 s58, 2
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr36
	s_cbranch_scc1 .LBB14_90
.LBB14_101:                             ;   in Loop: Header=BB14_84 Depth=2
	v_mov_b32_e32 v36, v25
	s_cmp_eq_u32 s58, 2
	s_cbranch_scc0 .LBB14_103
; %bb.102:                              ;   in Loop: Header=BB14_84 Depth=2
	v_cvt_f16_f32_e32 v36, v25
	s_delay_alu instid0(VALU_DEP_1)
	v_cvt_f32_f16_e32 v36, v36
.LBB14_103:                             ;   in Loop: Header=BB14_84 Depth=2
	s_cbranch_execnz .LBB14_82
.LBB14_104:                             ;   in Loop: Header=BB14_84 Depth=2
	v_mov_b32_e32 v36, v25
	s_cmp_lg_u32 s58, 1
	s_cbranch_scc1 .LBB14_82
; %bb.105:                              ;   in Loop: Header=BB14_84 Depth=2
	v_and_b32_e32 v36, 0x7f800000, v25
	s_delay_alu instid0(VALU_DEP_1) | instskip(SKIP_1) | instid1(SALU_CYCLE_1)
	v_cmp_ne_u32_e32 vcc_lo, 0x7f800000, v36
                                        ; implicit-def: $vgpr36
	s_and_saveexec_b32 s49, vcc_lo
	s_xor_b32 s49, exec_lo, s49
; %bb.106:                              ;   in Loop: Header=BB14_84 Depth=2
	v_bfe_u32 v36, v25, 16, 1
	s_delay_alu instid0(VALU_DEP_1)
	v_add3_u32 v36, v25, v36, 0x7fff
; %bb.107:                              ;   in Loop: Header=BB14_84 Depth=2
	s_and_not1_saveexec_b32 s49, s49
	s_cbranch_execz .LBB14_81
; %bb.108:                              ;   in Loop: Header=BB14_84 Depth=2
	v_and_b32_e32 v36, 0xffff, v25
	v_or_b32_e32 v37, 0x10000, v25
	s_delay_alu instid0(VALU_DEP_2) | instskip(NEXT) | instid1(VALU_DEP_2)
	v_cmp_eq_u32_e32 vcc_lo, 0, v36
	v_cndmask_b32_e32 v36, v37, v25, vcc_lo
	s_branch .LBB14_81
.LBB14_109:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s45
.LBB14_110:                             ;   in Loop: Header=BB14_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s42
	s_cbranch_execnz .LBB14_78
.LBB14_111:                             ;   in Loop: Header=BB14_6 Depth=1
	s_and_saveexec_b32 s12, s11
	s_cbranch_execz .LBB14_127
; %bb.112:                              ;   in Loop: Header=BB14_6 Depth=1
	v_add_nc_u32_e32 v9, v0, v32
	s_cmp_lt_u32 s48, 8
	s_mov_b32 s13, 0
	s_cselect_b32 s42, -1, 0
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
	s_branch .LBB14_115
.LBB14_113:                             ;   in Loop: Header=BB14_115 Depth=2
	s_mov_b32 m0, s48
	v_movrels_b32_e32 v15, v1
	s_waitcnt vmcnt(0) lgkmcnt(0)
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_fmac_f32_e32 v15, v14, v14
	v_movreld_b32_e32 v1, v15
.LBB14_114:                             ;   in Loop: Header=BB14_115 Depth=2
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
	s_cbranch_execz .LBB14_126
.LBB14_115:                             ;   Parent Loop BB14_6 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_delay_alu instid0(VALU_DEP_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_add_nc_u32_e32 v14, v32, v13
	v_cmp_gt_i32_e32 vcc_lo, s57, v14
	s_and_b32 s45, s42, vcc_lo
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s11, s45
	s_cbranch_execz .LBB14_114
; %bb.116:                              ;   in Loop: Header=BB14_115 Depth=2
	s_mov_b32 s50, -1
	s_mov_b32 s45, 0
	s_cmp_lt_i32 s58, 1
	s_mov_b32 s49, 0
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB14_120
; %bb.117:                              ;   in Loop: Header=BB14_115 Depth=2
	s_and_b32 vcc_lo, exec_lo, s50
	s_cbranch_vccnz .LBB14_123
.LBB14_118:                             ;   in Loop: Header=BB14_115 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccz .LBB14_124
.LBB14_119:                             ;   in Loop: Header=BB14_115 Depth=2
	s_and_not1_b32 vcc_lo, exec_lo, s45
	s_cbranch_vccnz .LBB14_113
	s_branch .LBB14_125
.LBB14_120:                             ;   in Loop: Header=BB14_115 Depth=2
	s_cmp_eq_u32 s58, 1
	s_mov_b32 s49, -1
                                        ; implicit-def: $vgpr14
	s_cbranch_scc0 .LBB14_122
; %bb.121:                              ;   in Loop: Header=BB14_115 Depth=2
	flat_load_u16 v14, v[9:10]
	s_mov_b32 s49, 0
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_lshlrev_b32_e32 v14, 16, v14
.LBB14_122:                             ;   in Loop: Header=BB14_115 Depth=2
	s_branch .LBB14_118
.LBB14_123:                             ;   in Loop: Header=BB14_115 Depth=2
	s_cmp_lg_u32 s58, 0
	s_mov_b32 s45, -1
	s_cselect_b32 s49, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 vcc_lo, exec_lo, s49
	s_cbranch_vccnz .LBB14_119
.LBB14_124:                             ;   in Loop: Header=BB14_115 Depth=2
	flat_load_u16 v14, v[9:10]
	s_waitcnt vmcnt(0) lgkmcnt(0)
	v_cvt_f32_f16_e32 v14, v14
	s_cbranch_execnz .LBB14_113
.LBB14_125:                             ;   in Loop: Header=BB14_115 Depth=2
	flat_load_b32 v14, v[11:12]
	s_branch .LBB14_113
.LBB14_126:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
.LBB14_127:                             ;   in Loop: Header=BB14_6 Depth=1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_or_b32 exec_lo, exec_lo, s12
	v_dual_mov_b32 v16, v8 :: v_dual_mov_b32 v13, v5
	v_dual_mov_b32 v28, 0 :: v_dual_mov_b32 v15, v7
	v_dual_mov_b32 v14, v6 :: v_dual_mov_b32 v11, v3
	v_dual_mov_b32 v12, v4 :: v_dual_mov_b32 v9, v1
	v_dual_mov_b32 v10, v2 :: v_dual_mov_b32 v27, 0
	s_and_not1_b32 vcc_lo, exec_lo, s40
	s_cbranch_vccnz .LBB14_151
.LBB14_128:                             ;   in Loop: Header=BB14_6 Depth=1
	ds_store_2addr_stride64_b32 v43, v27, v28 offset1:4
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s2
	s_cbranch_execz .LBB14_130
; %bb.129:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:2
	ds_load_b32 v3, v44 offset:512
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_130:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s3
	s_cbranch_execz .LBB14_132
; %bb.131:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:1
	ds_load_b32 v3, v44 offset:256
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_132:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s4
	s_cbranch_execz .LBB14_134
; %bb.133:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:32
	ds_load_b32 v3, v44 offset:128
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_134:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s5
	s_cbranch_execz .LBB14_136
; %bb.135:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:16
	ds_load_b32 v3, v44 offset:64
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_136:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s6
	s_cbranch_execz .LBB14_138
; %bb.137:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:8
	ds_load_b32 v3, v44 offset:32
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_138:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s7
	s_cbranch_execz .LBB14_140
; %bb.139:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:4
	ds_load_b32 v3, v44 offset:16
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_140:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s8
	s_cbranch_execz .LBB14_142
; %bb.141:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_2addr_b32 v[1:2], v43 offset1:2
	ds_load_b32 v3, v44 offset:8
	ds_load_b32 v4, v43 offset:1024
	s_waitcnt lgkmcnt(0)
	v_dual_add_f32 v1, v2, v1 :: v_dual_add_f32 v2, v3, v4
	ds_store_2addr_stride64_b32 v43, v1, v2 offset1:4
.LBB14_142:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s11, s9
	s_cbranch_execz .LBB14_144
; %bb.143:                              ;   in Loop: Header=BB14_6 Depth=1
	ds_load_b32 v3, v34 offset:32772
	ds_load_2addr_stride64_b32 v[1:2], v43 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v3, v1
	ds_store_b32 v43, v1
	ds_load_b32 v1, v34 offset:33796
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v43, v1 offset:1024
.LBB14_144:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s11
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s12, s9
	s_cbranch_execz .LBB14_150
; %bb.145:                              ;   in Loop: Header=BB14_6 Depth=1
	global_load_b32 v3, v34, s[46:47] offset:72
	ds_load_2addr_stride64_b32 v[1:2], v34 offset0:128 offset1:132
	s_mov_b32 s42, -1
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
	s_cbranch_vccnz .LBB14_147
; %bb.146:                              ;   in Loop: Header=BB14_6 Depth=1
	s_bfe_u32 s11, s13, 0x10010
	s_mov_b32 s42, 0
	s_add_i32 s11, s13, s11
	s_delay_alu instid0(SALU_CYCLE_1)
	s_addk_i32 s11, 0x7fff
.LBB14_147:                             ;   in Loop: Header=BB14_6 Depth=1
	s_and_not1_b32 vcc_lo, exec_lo, s42
	s_cbranch_vccnz .LBB14_149
; %bb.148:                              ;   in Loop: Header=BB14_6 Depth=1
	s_and_b32 s11, s13, 0xffff
	s_or_b32 s42, s13, 0x10000
	s_cmp_eq_u32 s11, 0
	s_cselect_b32 s11, s13, s42
.LBB14_149:                             ;   in Loop: Header=BB14_6 Depth=1
	s_ashr_i32 s45, s44, 31
	v_mov_b32_e32 v1, s11
	s_lshl_b64 s[46:47], s[44:45], 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_add_u32 s46, s30, s46
	s_addc_u32 s47, s31, s47
	global_store_d16_hi_b16 v34, v1, s[46:47]
.LBB14_150:                             ;   in Loop: Header=BB14_6 Depth=1
	s_or_b32 exec_lo, exec_lo, s12
.LBB14_151:                             ;   in Loop: Header=BB14_6 Depth=1
	s_waitcnt lgkmcnt(0)
	s_waitcnt_vscnt null, 0x0
	s_barrier
	buffer_gl0_inv
	s_add_i32 s44, s44, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_ge_i32 s44, s41
	s_cbranch_scc1 .LBB14_155
.LBB14_152:                             ;   in Loop: Header=BB14_6 Depth=1
	v_dual_mov_b32 v1, v9 :: v_dual_mov_b32 v2, v10
	v_dual_mov_b32 v3, v11 :: v_dual_mov_b32 v4, v12
	v_dual_mov_b32 v5, v13 :: v_dual_mov_b32 v6, v14
	v_dual_mov_b32 v7, v15 :: v_dual_mov_b32 v8, v16
	s_and_not1_b32 vcc_lo, exec_lo, s33
	s_mov_b32 s42, s43
	s_cbranch_vccz .LBB14_3
	s_branch .LBB14_6
.LBB14_153:
	s_cbranch_execnz .LBB14_178
	s_branch .LBB14_181
.LBB14_154:
	v_mov_b32_e32 v9, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mov_b32_e32 v10, v9
	v_mov_b32_e32 v11, v9
	v_mov_b32_e32 v12, v9
	v_mov_b32_e32 v13, v9
	v_mov_b32_e32 v14, v9
	v_mov_b32_e32 v15, v9
	v_mov_b32_e32 v16, v9
.LBB14_155:
	s_load_b64 s[8:9], s[0:1], 0x60
	v_lshl_or_b32 v3, v0, 2, 0x8000
	v_cmp_gt_u32_e64 s0, 64, v0
	v_cmp_gt_u32_e64 s1, 32, v0
	v_cmp_gt_u32_e64 s2, 16, v0
	v_cmp_gt_u32_e64 s3, 8, v0
	v_cmp_gt_u32_e64 s4, 4, v0
	v_cmp_gt_u32_e64 s5, 2, v0
	v_cmp_eq_u32_e64 s6, 0, v0
	v_mov_b32_e32 v4, 0
	s_mov_b32 s12, 0
	v_cmp_gt_u32_e32 vcc_lo, 0x80, v0
	s_branch .LBB14_157
.LBB14_156:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s13
	s_add_i32 s12, s12, 1
	s_delay_alu instid0(SALU_CYCLE_1)
	s_cmp_lg_u32 s12, 8
	s_barrier
	buffer_gl0_inv
	s_cbranch_scc0 .LBB14_177
.LBB14_157:                             ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB14_176 Depth 2
	s_mov_b32 m0, s12
	v_movrels_b32_e32 v1, v9
	ds_store_b32 v3, v1
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, vcc_lo
	s_cbranch_execz .LBB14_159
; %bb.158:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v3 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_159:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s0
	s_cbranch_execz .LBB14_161
; %bb.160:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_stride64_b32 v[1:2], v3 offset1:1
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_161:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s1
	s_cbranch_execz .LBB14_163
; %bb.162:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_b32 v[1:2], v3 offset1:32
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_163:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s2
	s_cbranch_execz .LBB14_165
; %bb.164:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_b32 v[1:2], v3 offset1:16
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_165:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s3
	s_cbranch_execz .LBB14_167
; %bb.166:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_b32 v[1:2], v3 offset1:8
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_167:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s4
	s_cbranch_execz .LBB14_169
; %bb.168:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_b32 v[1:2], v3 offset1:4
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_169:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s5
	s_cbranch_execz .LBB14_171
; %bb.170:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_2addr_b32 v[1:2], v3 offset1:2
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v2, v1
	ds_store_b32 v3, v1
.LBB14_171:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	s_and_saveexec_b32 s7, s6
	s_cbranch_execz .LBB14_173
; %bb.172:                              ;   in Loop: Header=BB14_157 Depth=1
	ds_load_b32 v1, v4 offset:32772
	ds_load_b32 v2, v3
	s_waitcnt lgkmcnt(0)
	v_add_f32_e32 v1, v1, v2
	ds_store_b32 v3, v1
.LBB14_173:                             ;   in Loop: Header=BB14_157 Depth=1
	s_or_b32 exec_lo, exec_lo, s7
	s_waitcnt lgkmcnt(0)
	s_barrier
	buffer_gl0_inv
	ds_load_b32 v1, v4 offset:32768
	s_waitcnt lgkmcnt(0)
	v_cmp_neq_f32_e64 s7, 0, v1
	s_and_b32 s7, s6, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_saveexec_b32 s13, s7
	s_cbranch_execz .LBB14_156
; %bb.174:                              ;   in Loop: Header=BB14_157 Depth=1
	s_mov_b32 s14, exec_lo
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(VALU_DEP_1)
	v_mbcnt_lo_u32_b32 v2, s14, 0
	v_cmp_eq_u32_e64 s7, 0, v2
	s_and_b32 s7, exec_lo, s7
	s_delay_alu instid0(SALU_CYCLE_1)
	s_mov_b32 exec_lo, s7
	s_cbranch_execz .LBB14_156
; %bb.175:                              ;   in Loop: Header=BB14_157 Depth=1
	s_mul_i32 s7, s12, s34
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_add_i32 s10, s7, s15
	s_ashr_i32 s11, s10, 31
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_lshl_b64 s[10:11], s[10:11], 2
	s_add_u32 s10, s8, s10
	s_addc_u32 s11, s9, s11
	s_bcnt1_i32_b32 s7, s14
	global_load_b32 v2, v4, s[10:11]
	v_cvt_f32_ubyte0_e32 v5, s7
	s_mov_b32 s14, 0
	s_delay_alu instid0(VALU_DEP_1)
	v_mul_f32_e32 v5, v1, v5
.LBB14_176:                             ;   Parent Loop BB14_157 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	s_waitcnt vmcnt(0)
	s_delay_alu instid0(VALU_DEP_1)
	v_add_f32_e32 v1, v2, v5
	global_atomic_cmpswap_b32 v1, v4, v[1:2], s[10:11] glc
	s_waitcnt vmcnt(0)
	v_cmp_eq_u32_e64 s7, v1, v2
	v_mov_b32_e32 v2, v1
	s_or_b32 s14, s7, s14
	s_delay_alu instid0(SALU_CYCLE_1)
	s_and_not1_b32 exec_lo, exec_lo, s14
	s_cbranch_execnz .LBB14_176
	s_branch .LBB14_156
.LBB14_177:
	s_branch .LBB14_181
.LBB14_178:
	v_cmp_eq_u32_e32 vcc_lo, 0, v0
	s_cmp_gt_i32 s35, 0
	s_cselect_b32 s0, -1, 0
	s_delay_alu instid0(SALU_CYCLE_1) | instskip(NEXT) | instid1(SALU_CYCLE_1)
	s_and_b32 s0, vcc_lo, s0
	s_and_saveexec_b32 s1, s0
	s_cbranch_execz .LBB14_181
; %bb.179:
	v_mov_b32_e32 v0, 0
	.p2align	6
.LBB14_180:                             ; =>This Inner Loop Header: Depth=1
	global_load_b32 v1, v0, s[20:21]
	s_add_i32 s35, s35, -1
	s_add_u32 s20, s20, 4
	s_addc_u32 s21, s21, 0
	s_waitcnt vmcnt(0)
	global_store_b32 v0, v1, s[24:25]
	global_load_b32 v1, v0, s[22:23]
	s_add_u32 s24, s24, 4
	s_addc_u32 s25, s25, 0
	s_add_u32 s22, s22, 4
	s_addc_u32 s23, s23, 0
	s_waitcnt vmcnt(0)
	global_store_b32 v0, v1, s[26:27]
	s_add_u32 s26, s26, 4
	s_addc_u32 s27, s27, 0
	s_cmp_eq_u32 s35, 0
	s_cbranch_scc0 .LBB14_180
.LBB14_181:
	s_endpgm
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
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
		.amdhsa_next_free_sgpr 70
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
	.section	.text._Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,"axG",@progbits,_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii,comdat
.Lfunc_end14:
	.size	_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii, .Lfunc_end14-_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
                                        ; -- End function
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.num_vgpr, 64
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.num_agpr, 0
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.numbered_sgpr, 70
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.private_seg_size, 0
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.uses_vcc, 1
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.uses_flat_scratch, 0
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_dyn_sized_stack, 0
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_recursion, 0
	.set _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.has_indirect_call, 0
	.section	.AMDGPU.csdata,"",@progbits
; Kernel info:
; codeLenInByte = 8308
; TotalNumSgprs: 72
; NumVgprs: 64
; ScratchSize: 0
; MemoryBound: 1
; FloatMode: 240
; IeeeMode: 1
; LDSByteSize: 37908 bytes/workgroup (compile time only)
; SGPRBlocks: 8
; VGPRBlocks: 7
; NumSGPRsForWavesPerEU: 72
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
	.p2alignl 7, 3214868480
	.fill 96, 4, 3214868480
	.section	.AMDGPU.gpr_maximums,"",@progbits
	.set amdgpu.max_num_vgpr, 0
	.set amdgpu.max_num_agpr, 0
	.set amdgpu.max_num_sgpr, 0
	.text
	.protected	g_blapo_gfinite         ; @g_blapo_gfinite
	.type	g_blapo_gfinite,@object
	.data
	.globl	g_blapo_gfinite
	.p2align	2, 0x0
g_blapo_gfinite:
	.long	1                               ; 0x1
	.size	g_blapo_gfinite, 4

	.type	__hip_cuid_fe54c75df1fb6783,@object ; @__hip_cuid_fe54c75df1fb6783
	.section	.bss,"aw",@nobits
	.globl	__hip_cuid_fe54c75df1fb6783
__hip_cuid_fe54c75df1fb6783:
	.byte	0                               ; 0x0
	.size	__hip_cuid_fe54c75df1fb6783, 1

	.ident	"clang version 21.0.0git (git@github.com:AMD-Lightning-Internal/llvm-project 590b9320a5be90e40268759c6203c01fde121e68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym g_blapo_gfinite
	.addrsig_sym __hip_cuid_fe54c75df1fb6783
	.amdgpu_metadata
---
amdhsa.kernels:
  - .args:           []
    .group_segment_fixed_size: 0
    .kernarg_segment_align: 4
    .kernarg_segment_size: 0
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z14blapo_gf_resetv
    .private_segment_fixed_size: 0
    .sgpr_count:     2
    .sgpr_spill_count: 0
    .symbol:         _Z14blapo_gf_resetv.kd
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
      - .offset:         24
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         28
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         32
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         36
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         38
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         40
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         42
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         44
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         46
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         64
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         72
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         80
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         88
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 1024
    .kernarg_segment_align: 8
    .kernarg_segment_size: 280
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z13blapo_gf_scanPKxPKii
    .private_segment_fixed_size: 0
    .sgpr_count:     20
    .sgpr_spill_count: 0
    .symbol:         _Z13blapo_gf_scanPKxPKii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     14
    .vgpr_spill_count: 0
    .wavefront_size: 32
    .workgroup_processor_mode: 1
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
      - .address_space:  global
        .offset:         16
        .size:           8
        .value_kind:     global_buffer
      - .offset:         24
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .offset:         40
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
    .group_segment_fixed_size: 8192
    .kernarg_segment_align: 8
    .kernarg_segment_size: 304
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z14blapo_rg_tiledPKxPKiS2_iPfi
    .private_segment_fixed_size: 0
    .sgpr_count:     26
    .sgpr_spill_count: 0
    .symbol:         _Z14blapo_rg_tiledPKxPKiS2_iPfi.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     22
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
      - .offset:         108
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
    .group_segment_fixed_size: 5140
    .kernarg_segment_align: 8
    .kernarg_segment_size: 368
    .language:       OpenCL C
    .language_version:
      - 2
      - 0
    .max_flat_workgroup_size: 1024
    .name:           _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
    .private_segment_fixed_size: 0
    .sgpr_count:     72
    .sgpr_spill_count: 0
    .symbol:         _Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     63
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
      - .offset:         108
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
    .name:           _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii
    .private_segment_fixed_size: 0
    .sgpr_count:     72
    .sgpr_spill_count: 0
    .symbol:         _Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     64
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
	.def	"?__device_stub__blapo_gf_reset@@YAXXZ";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_gf_reset@@YAXXZ" # -- Begin function ?__device_stub__blapo_gf_reset@@YAXXZ
	.p2align	4
"?__device_stub__blapo_gf_reset@@YAXXZ": # @"?__device_stub__blapo_gf_reset@@YAXXZ"
.seh_proc "?__device_stub__blapo_gf_reset@@YAXXZ"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$104, %rsp
	.seh_stackalloc 104
	.seh_endprologue
	leaq	88(%rsp), %rsi
	leaq	72(%rsp), %rdi
	leaq	56(%rsp), %r8
	leaq	48(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	56(%rsp), %rax
	movq	48(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_gf_reset@@YAXXZ"(%rip), %rcx
	leaq	64(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$104, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z" # -- Begin function ?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z
	.p2align	4
"?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z": # @"?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z"
.seh_proc "?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$152, %rsp
	.seh_stackalloc 152
	.seh_endprologue
	movl	%r8d, 60(%rsp)
	movq	%rdx, 88(%rsp)
	movq	%rcx, 80(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 96(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 104(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	136(%rsp), %rsi
	leaq	120(%rsp), %rdi
	leaq	72(%rsp), %r8
	leaq	64(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	72(%rsp), %rax
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_gf_scan@@YAXPEB_JPEBHH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$152, %rsp
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_finite_or;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_finite_or            # -- Begin function snor_blapo_finite_or
	.p2align	4
snor_blapo_finite_or:                   # @snor_blapo_finite_or
.seh_proc snor_blapo_finite_or
# %bb.0:
	subq	$56, %rsp
	.seh_stackalloc 56
	.seh_endprologue
	xorl	%eax, %eax
	testl	%ecx, %ecx
	setne	%al
	movl	%eax, 52(%rsp)
	movl	$1, 32(%rsp)
	leaq	"?g_blapo_gfinite@@3HA"(%rip), %rcx
	leaq	52(%rsp), %rdx
	movl	$4, %r8d
	xorl	%r9d, %r9d
	callq	hipMemcpyToSymbol
	nop
	.seh_startepilogue
	addq	$56, %rsp
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	snor_blapo_set_global_finite;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_set_global_finite    # -- Begin function snor_blapo_set_global_finite
	.p2align	4
snor_blapo_set_global_finite:           # @snor_blapo_set_global_finite
.seh_proc snor_blapo_set_global_finite
# %bb.0:
	subq	$56, %rsp
	.seh_stackalloc 56
	.seh_endprologue
	testl	%ecx, %ecx
	setne	g_gf_enabled(%rip)
	movl	$1, 52(%rsp)
	movl	$1, 32(%rsp)
	leaq	"?g_blapo_gfinite@@3HA"(%rip), %rcx
	leaq	52(%rsp), %rdx
	movl	$4, %r8d
	xorl	%r9d, %r9d
	callq	hipMemcpyToSymbol
	nop
	.seh_startepilogue
	addq	$56, %rsp
	.seh_endepilogue
	retq
	.seh_endproc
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
	je	.LBB5_3
# %bb.1:
	testb	$1, g_blapo_events_ready(%rip)
	jne	.LBB5_3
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
.LBB5_3:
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
	jne	.LBB6_6
# %bb.1:
	movl	g_blapo_profile_nk(%rip), %r14d
	leal	-7(%r14), %eax
	cmpl	$-6, %eax
	jb	.LBB6_6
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
	je	.LBB6_5
# %bb.3:
	decq	%r14
	leaq	g_blapo_ev+24(%rip), %r15
	xorl	%r12d, %r12d
	leaq	40(%rsp), %rdi
	leaq	36(%rsp), %rbx
	.p2align	4
.LBB6_4:                                # =>This Inner Loop Header: Depth=1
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
	jne	.LBB6_4
.LBB6_5:
	movl	$0, 44(%rsp)
	movq	g_blapo_ev+104(%rip), %r8
	movq	g_blapo_ev+96(%rip), %rdx
	leaq	44(%rsp), %rcx
	callq	hipEventElapsedTime
	movss	44(%rsp), %xmm0                 # xmm0 = mem[0],zero,zero,zero
	subss	%xmm6, %xmm0
	movss	%xmm0, 60(%rsi)
.LBB6_6:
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
	.def	"?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z";
	.scl	2;
	.type	32;
	.endef
	.globl	"?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z" # -- Begin function ?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z
	.p2align	4
"?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z": # @"?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"
.seh_proc "?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$184, %rsp
	.seh_stackalloc 184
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
	leaq	240(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	248(%rsp), %rax
	movq	%rax, 136(%rsp)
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
	leaq	"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"(%rip), %rcx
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
	subq	$408, %rsp                      # imm = 0x198
	.seh_stackalloc 408
	.seh_endprologue
	movq	%r9, 104(%rsp)                  # 8-byte Spill
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movl	560(%rsp), %ebx
	cmpl	$0, 584(%rsp)
	je	.LBB18_1
# %bb.2:
	movq	552(%rsp), %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	jmp	.LBB18_3
.LBB18_1:
	movq	$0, 112(%rsp)                   # 8-byte Folded Spill
.LBB18_3:
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movl	%ebx, %r8d
	callq	"?gf_begin@@YAXPEB_JPEBHH@Z"
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_8
# %bb.4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB18_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB18_8:
	movl	568(%rsp), %r13d
	movq	512(%rsp), %rbp
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 396(%rsp)
	movl	$1, 404(%rsp)
	movabsq	$4294967297, %r12               # imm = 0x100000001
	movq	%r12, 384(%rsp)
	movl	$1, 392(%rsp)
	leaq	384(%rsp), %rcx
	leaq	396(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB18_9
# %bb.10:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_11
	jmp	.LBB18_15
.LBB18_9:
	movl	%r13d, 48(%rsp)
	movq	%rbp, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	152(%rsp), %r14
	leaq	136(%rsp), %r15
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
	leaq	176(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_15
.LBB18_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB18_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB18_15:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 372(%rsp)
	movl	$1, 380(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%ebx, %ecx
	cmovgel	%ebx, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 360(%rsp)
	movq	%r12, 364(%rsp)
	leaq	360(%rsp), %rcx
	leaq	372(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB18_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_18
	jmp	.LBB18_22
.LBB18_16:
	movl	%r13d, 80(%rsp)
	movq	%rbp, 72(%rsp)
	movl	%ebx, 96(%rsp)
	movq	%rdi, 64(%rsp)
	movq	%rsi, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	152(%rsp), %r14
	leaq	136(%rsp), %r15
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
	leaq	176(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_22
.LBB18_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_22
# %bb.19:
	movq	g_blapo_ev+32(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_22
# %bb.20:
	cmpl	$2, g_blapo_profile_nk(%rip)
	jg	.LBB18_22
# %bb.21:
	movl	$3, g_blapo_profile_nk(%rip)
.LBB18_22:
	movq	528(%rsp), %rbx
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 348(%rsp)
	movl	$1, 356(%rsp)
	movq	%r12, 336(%rsp)
	movl	$1, 344(%rsp)
	leaq	336(%rsp), %rcx
	leaq	348(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB18_23
# %bb.24:
	movl	576(%rsp), %ebp
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_25
	jmp	.LBB18_29
.LBB18_23:
	movq	520(%rsp), %rax
	movl	%r13d, 96(%rsp)
	movq	%rbx, 72(%rsp)
	movq	104(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, 64(%rsp)
	movq	%rax, 56(%rsp)
	movq	%rbp, 48(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	152(%rsp), %r14
	leaq	136(%rsp), %r15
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
	leaq	176(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	movl	576(%rsp), %ebp
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_29
.LBB18_25:
	movq	g_blapo_ev+40(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_29
# %bb.26:
	movq	g_blapo_ev+48(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_29
# %bb.27:
	cmpl	$3, g_blapo_profile_nk(%rip)
	jg	.LBB18_29
# %bb.28:
	movl	$4, g_blapo_profile_nk(%rip)
.LBB18_29:
	movq	544(%rsp), %r14
	movq	536(%rsp), %r13
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 324(%rsp)
	movl	$1, 332(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%ebp, %ecx
	cmovgel	%ebp, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 312(%rsp)
	movq	%r12, 316(%rsp)
	leaq	312(%rsp), %rcx
	leaq	324(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB18_30
# %bb.31:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_32
	jmp	.LBB18_36
.LBB18_30:
	movl	%ebp, 172(%rsp)
	movl	584(%rsp), %eax
	movl	%eax, 168(%rsp)
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 72(%rsp)
	movq	%r14, 64(%rsp)
	movq	%r13, 56(%rsp)
	movq	%rbx, 48(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 88(%rsp)
	movl	560(%rsp), %eax
	movl	%eax, 164(%rsp)
	movq	%rdi, 80(%rsp)
	movq	%rsi, 96(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	164(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	172(%rsp), %rax
	movq	%rax, 248(%rsp)
	movq	%r14, %rbx
	leaq	152(%rsp), %r14
	leaq	136(%rsp), %r15
	leaq	128(%rsp), %r8
	leaq	120(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	128(%rsp), %rax
	movq	120(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rcx
	leaq	176(%rsp), %r9
	movq	%r14, %rdx
	movq	%rbx, %r14
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_36
.LBB18_32:
	movq	g_blapo_ev+56(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_36
# %bb.33:
	movq	g_blapo_ev+64(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_36
# %bb.34:
	cmpl	$4, g_blapo_profile_nk(%rip)
	jg	.LBB18_36
# %bb.35:
	movl	$5, g_blapo_profile_nk(%rip)
.LBB18_36:
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 300(%rsp)
	movl	$1, 308(%rsp)
	movq	%r12, 288(%rsp)
	movl	$1, 296(%rsp)
	leaq	288(%rsp), %rcx
	leaq	300(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	movl	560(%rsp), %ebx
	je	.LBB18_37
# %bb.38:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_39
	jmp	.LBB18_43
.LBB18_37:
	movl	568(%rsp), %eax
	movl	%eax, 80(%rsp)
	movq	%r14, 72(%rsp)
	movq	%r13, 64(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	152(%rsp), %r14
	leaq	136(%rsp), %r15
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
	leaq	176(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_43
.LBB18_39:
	movq	g_blapo_ev+72(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_43
# %bb.40:
	movq	g_blapo_ev+80(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_43
# %bb.41:
	cmpl	$5, g_blapo_profile_nk(%rip)
	jg	.LBB18_43
# %bb.42:
	movl	$6, g_blapo_profile_nk(%rip)
.LBB18_43:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 276(%rsp)
	movl	$1, 284(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%ebp, %ecx
	cmovgel	%ebp, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 264(%rsp)
	movq	%r12, 268(%rsp)
	leaq	264(%rsp), %rcx
	leaq	276(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB18_44
# %bb.45:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB18_46
	jmp	.LBB18_48
.LBB18_44:
	movl	%ebp, 96(%rsp)
	movl	584(%rsp), %eax
	movl	%eax, 128(%rsp)
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 72(%rsp)
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 64(%rsp)
	movl	%ebx, 120(%rsp)
	movq	%rdi, 56(%rsp)
	movq	%rsi, 48(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	152(%rsp), %rsi
	leaq	136(%rsp), %rdi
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
	leaq	176(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB18_48
.LBB18_46:
	movq	g_blapo_ev+88(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB18_48
# %bb.47:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB18_48:
	nop
	.seh_startepilogue
	addq	$408, %rsp                      # imm = 0x198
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
	.def	"?gf_begin@@YAXPEB_JPEBHH@Z";
	.scl	3;
	.type	32;
	.endef
	.p2align	4                               # -- Begin function ?gf_begin@@YAXPEB_JPEBHH@Z
"?gf_begin@@YAXPEB_JPEBHH@Z":           # @"?gf_begin@@YAXPEB_JPEBHH@Z"
.seh_proc "?gf_begin@@YAXPEB_JPEBHH@Z"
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
	subq	$200, %rsp
	.seh_stackalloc 200
	.seh_endprologue
	cmpb	$1, g_gf_enabled(%rip)
	jne	.LBB19_5
# %bb.1:
	movl	%r8d, %ebx
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movabsq	$4294967297, %r12               # imm = 0x100000001
	movq	%r12, 148(%rsp)
	movl	$1, 156(%rsp)
	movq	%r12, 136(%rsp)
	movl	$1, 144(%rsp)
	leaq	136(%rsp), %rcx
	leaq	148(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB19_3
# %bb.2:
	leaq	160(%rsp), %r14
	leaq	184(%rsp), %r15
	leaq	96(%rsp), %r8
	leaq	48(%rsp), %r9
	movq	%r14, %rcx
	movq	%r15, %rdx
	callq	__hipPopCallConfiguration
	movq	96(%rsp), %rax
	movq	48(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_gf_reset@@YAXXZ"(%rip), %rcx
	leaq	64(%rsp), %r9
	movq	%r14, %rdx
	movq	%r15, %r8
	callq	hipLaunchKernel
.LBB19_3:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 124(%rsp)
	movl	$1, 132(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%ebx, %ecx
	cmovgel	%ebx, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	%eax, 112(%rsp)
	movq	%r12, 116(%rsp)
	leaq	112(%rsp), %rcx
	leaq	124(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB19_5
# %bb.4:
	movl	%ebx, 60(%rsp)
	movq	%rdi, 48(%rsp)
	movq	%rsi, 64(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	184(%rsp), %rsi
	leaq	96(%rsp), %rdi
	leaq	88(%rsp), %r8
	leaq	80(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	88(%rsp), %rax
	movq	80(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_gf_scan@@YAXPEB_JPEBHH@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
.LBB19_5:
	nop
	.seh_startepilogue
	addq	$200, %rsp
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
	movl	552(%rsp), %ebp
	testl	%r15d, %r15d
	je	.LBB20_1
# %bb.2:
	movq	528(%rsp), %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	jmp	.LBB20_3
.LBB20_1:
	movq	$0, 168(%rsp)                   # 8-byte Folded Spill
.LBB20_3:
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movl	%ebp, %r8d
	callq	"?gf_begin@@YAXPEB_JPEBHH@Z"
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB20_8
# %bb.4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB20_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB20_8:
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
	je	.LBB20_9
# %bb.10:
	movl	568(%rsp), %r14d
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB20_11
	jmp	.LBB20_15
.LBB20_9:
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
	movl	%ebp, 56(%rsp)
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
	jne	.LBB20_15
.LBB20_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB20_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB20_15:
	movq	%r12, 188(%rsp)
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
	je	.LBB20_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB20_18
	jmp	.LBB20_20
.LBB20_16:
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
	movl	%ebp, 156(%rsp)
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
	jne	.LBB20_20
.LBB20_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB20_20
# %bb.19:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB20_20:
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
	jne	.LBB21_2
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
.LBB21_2:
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
	jne	.LBB21_4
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
.LBB21_4:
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
	jne	.LBB21_6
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
.LBB21_6:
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
	.def	snor_blapo_ine_init_tiled;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_ine_init_tiled       # -- Begin function snor_blapo_ine_init_tiled
	.p2align	4
snor_blapo_ine_init_tiled:              # @snor_blapo_ine_init_tiled
.seh_proc snor_blapo_ine_init_tiled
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
	movq	%r9, %r15
	movq	%r8, %r14
	movq	%rdx, %rbx
	movq	%rcx, %rdi
	movl	400(%rsp), %r13d
	movl	392(%rsp), %esi
	movq	368(%rsp), %r12
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 252(%rsp)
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
	jne	.LBB22_2
# %bb.1:
	movl	%r13d, 56(%rsp)
	movq	%r12, 80(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	176(%rsp), %r13
	leaq	160(%rsp), %r12
	leaq	72(%rsp), %r8
	leaq	64(%rsp), %r9
	movq	%r13, %rcx
	movq	%r12, %rdx
	callq	__hipPopCallConfiguration
	movq	72(%rsp), %rax
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%r13, %rdx
	movl	400(%rsp), %r13d
	movq	%r12, %r8
	movq	368(%rsp), %r12
	callq	hipLaunchKernel
.LBB22_2:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 228(%rsp)
	movl	$1, 236(%rsp)
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	cmpl	%esi, %ecx
	cmovgel	%esi, %ecx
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
	jne	.LBB22_4
# %bb.3:
	movl	%r13d, 52(%rsp)
	movq	%r12, 80(%rsp)
	movl	%esi, 108(%rsp)
	movq	%r14, 72(%rsp)
	movq	%rbx, 64(%rsp)
	movq	%rdi, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	108(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	176(%rsp), %rdi
	leaq	160(%rsp), %rbx
	leaq	96(%rsp), %r8
	leaq	88(%rsp), %r9
	movq	%rdi, %rcx
	movq	%rbx, %rdx
	callq	__hipPopCallConfiguration
	movq	96(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%rdi, %rdx
	movq	%rbx, %r8
	callq	hipLaunchKernel
.LBB22_4:
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 204(%rsp)
	movl	$1, 212(%rsp)
	movq	%rbp, 192(%rsp)
	movl	$1, 200(%rsp)
	leaq	192(%rsp), %rcx
	leaq	204(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB22_6
# %bb.5:
	movq	384(%rsp), %rax
	movq	376(%rsp), %rcx
	movl	%r13d, 52(%rsp)
	movq	%rax, 80(%rsp)
	movq	%r15, 72(%rsp)
	movq	%rcx, 64(%rsp)
	movq	%r12, 56(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 112(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 120(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	176(%rsp), %rsi
	leaq	160(%rsp), %rdi
	leaq	96(%rsp), %r8
	leaq	88(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	96(%rsp), %rax
	movq	88(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rcx
	leaq	112(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
.LBB22_6:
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
	movq	%r8, %r13
	movq	%rdx, %rbp
	movq	%rcx, %r14
	movl	512(%rsp), %edi
	cmpl	$0, 544(%rsp)
	je	.LBB25_1
# %bb.2:
	movq	504(%rsp), %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	jmp	.LBB25_3
.LBB25_1:
	movq	$0, 120(%rsp)                   # 8-byte Folded Spill
.LBB25_3:
	movl	528(%rsp), %ebx
	movq	%r14, %rcx
	movq	%rbp, %rdx
	movl	%edi, %r8d
	callq	"?gf_begin@@YAXPEB_JPEBHH@Z"
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB25_8
# %bb.4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB25_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB25_8:
	movq	488(%rsp), %r15
	movabsq	$4294967552, %rsi               # imm = 0x100000100
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movq	%rsi, 348(%rsp)
	cmpl	%ebx, %ecx
	cmovgel	%ebx, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 356(%rsp)
	movl	%eax, 336(%rsp)
	movabsq	$4294967297, %rbx               # imm = 0x100000001
	movq	%rbx, 340(%rsp)
	leaq	336(%rsp), %rcx
	leaq	348(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB25_9
# %bb.10:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB25_11
	jmp	.LBB25_15
.LBB25_9:
	movl	528(%rsp), %eax
	movl	%eax, 100(%rsp)
	movl	544(%rsp), %eax
	movl	%eax, 96(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 88(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 80(%rsp)
	movq	%r15, 72(%rsp)
	movq	472(%rsp), %rax
	movq	%rax, 64(%rsp)
	movq	%r13, 56(%rsp)
	movl	%edi, 140(%rsp)
	movq	%rbp, 48(%rsp)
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
	movq	%r15, %rbx
	leaq	144(%rsp), %r15
	movq	%rbp, %rdi
	movq	%r14, %rbp
	movq	%rsi, %r14
	movq	%r13, %rsi
	leaq	248(%rsp), %r13
	leaq	104(%rsp), %r8
	leaq	128(%rsp), %r9
	movq	%r15, %rcx
	movq	%r13, %rdx
	callq	__hipPopCallConfiguration
	movq	104(%rsp), %rax
	movq	128(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rcx
	leaq	160(%rsp), %r9
	movq	%r15, %rdx
	movq	%rbx, %r15
	movq	%r13, %r8
	movq	%rsi, %r13
	movq	%r14, %rsi
	movabsq	$4294967297, %rbx               # imm = 0x100000001
	movq	%rbp, %r14
	movq	%rdi, %rbp
	movl	512(%rsp), %edi
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB25_15
.LBB25_11:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_15
# %bb.12:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_15
# %bb.13:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB25_15
# %bb.14:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB25_15:
	movabsq	$4294967360, %rax               # imm = 0x100000040
	movq	%rax, 324(%rsp)
	movl	$1, 332(%rsp)
	movq	%rbx, 312(%rsp)
	movl	$1, 320(%rsp)
	leaq	312(%rsp), %rcx
	leaq	324(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB25_16
# %bb.17:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB25_18
	jmp	.LBB25_22
.LBB25_16:
	movl	520(%rsp), %eax
	movl	%eax, 48(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 88(%rsp)
	movq	%r15, 80(%rsp)
	movq	%r13, 72(%rsp)
	leaq	72(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	144(%rsp), %rcx
	movq	%rbp, %r15
	movq	%r14, %rbp
	movq	%rbx, %r14
	movq	%rsi, %rbx
	movq	%r13, %rsi
	movq	%r12, %r13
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
	movq	%r13, %r12
	movq	%rsi, %r13
	movq	%rbx, %rsi
	movq	%r14, %rbx
	movq	%rbp, %r14
	movq	%r15, %rbp
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB25_22
.LBB25_18:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_22
# %bb.19:
	movq	g_blapo_ev+32(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_22
# %bb.20:
	cmpl	$2, g_blapo_profile_nk(%rip)
	jg	.LBB25_22
# %bb.21:
	movl	$3, g_blapo_profile_nk(%rip)
.LBB25_22:
	movq	%rsi, 300(%rsp)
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
	movq	%rbx, 292(%rsp)
	leaq	288(%rsp), %rcx
	leaq	300(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB25_23
# %bb.24:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB25_25
	jmp	.LBB25_29
.LBB25_23:
	movl	536(%rsp), %eax
	movl	%eax, 104(%rsp)
	movq	%r12, 88(%rsp)
	movl	%r15d, 128(%rsp)
	movl	544(%rsp), %eax
	movl	%eax, 100(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, 80(%rsp)
	movq	%r13, 72(%rsp)
	movl	%edi, 96(%rsp)
	movq	%rbp, 64(%rsp)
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
	movq	%rbx, %rbp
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
	movq	%rbp, %rbx
	movq	%r14, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB25_29
.LBB25_25:
	movq	g_blapo_ev+40(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_29
# %bb.26:
	movq	g_blapo_ev+48(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_29
# %bb.27:
	cmpl	$3, g_blapo_profile_nk(%rip)
	jg	.LBB25_29
# %bb.28:
	movl	$4, g_blapo_profile_nk(%rip)
.LBB25_29:
	movq	%rsi, 276(%rsp)
	movl	$1, 284(%rsp)
	movl	520(%rsp), %eax
	movl	%eax, 264(%rsp)
	movq	%rbx, 268(%rsp)
	leaq	264(%rsp), %rcx
	leaq	276(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB25_30
# %bb.31:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB25_32
	jmp	.LBB25_34
.LBB25_30:
	movq	480(%rsp), %rax
	movq	464(%rsp), %rcx
	movl	536(%rsp), %edx
	movl	%edx, 104(%rsp)
	movq	472(%rsp), %rdx
	movq	%rdx, 88(%rsp)
	movq	%rax, 80(%rsp)
	movq	%r13, 72(%rsp)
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
	jne	.LBB25_34
.LBB25_32:
	movq	g_blapo_ev+56(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB25_34
# %bb.33:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB25_34:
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
	subq	$312, %rsp                      # imm = 0x138
	.seh_stackalloc 312
	.seh_endprologue
	movq	%r9, %rsi
	movq	%r8, %rdi
	movq	%rdx, %r14
	movq	%rcx, %rbx
	movl	520(%rsp), %r15d
	movl	488(%rsp), %ebp
	testl	%r15d, %r15d
	je	.LBB26_1
# %bb.2:
	movq	480(%rsp), %r12
	jmp	.LBB26_3
.LBB26_1:
	xorl	%r12d, %r12d
.LBB26_3:
	movl	504(%rsp), %r13d
	movq	%rbx, %rcx
	movq	%r14, %rdx
	movl	%ebp, %r8d
	callq	"?gf_begin@@YAXPEB_JPEBHH@Z"
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB26_8
# %bb.4:
	movl	$0, g_blapo_profile_nk(%rip)
	movq	g_blapo_ev+96(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB26_8
# %bb.5:
	movq	g_blapo_ev(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB26_8
# %bb.6:
	cmpl	$0, g_blapo_profile_nk(%rip)
	jg	.LBB26_8
# %bb.7:
	movl	$1, g_blapo_profile_nk(%rip)
.LBB26_8:
	movl	%r13d, 104(%rsp)
	movl	%r15d, 96(%rsp)
	movq	%r12, 88(%rsp)
	movq	472(%rsp), %rax
	movq	%rax, 80(%rsp)
	movq	464(%rsp), %rax
	movq	%rax, 72(%rsp)
	movq	456(%rsp), %rax
	movq	%rax, 64(%rsp)
	movq	448(%rsp), %rax
	movq	%rax, 56(%rsp)
	movq	440(%rsp), %rax
	movq	%rax, 48(%rsp)
	movl	496(%rsp), %r13d
	movl	%r13d, 128(%rsp)
	movl	512(%rsp), %r15d
	movl	%r15d, 120(%rsp)
	movq	%rsi, 112(%rsp)
	movq	424(%rsp), %r12
	movq	%r12, 40(%rsp)
	movq	%rdi, 32(%rsp)
	movq	%r14, %r8
	movl	%ebp, %r9d
	xorl	%ecx, %ecx
	movq	%rbx, %rdx
	callq	"?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z"
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB26_13
# %bb.9:
	movq	g_blapo_ev+8(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB26_13
# %bb.10:
	movq	g_blapo_ev+16(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB26_13
# %bb.11:
	cmpl	$1, g_blapo_profile_nk(%rip)
	jg	.LBB26_13
# %bb.12:
	movl	$2, g_blapo_profile_nk(%rip)
.LBB26_13:
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 212(%rsp)
	movl	$1, 220(%rsp)
	movl	%r13d, 200(%rsp)
	movabsq	$4294967297, %rax               # imm = 0x100000001
	movq	%rax, 204(%rsp)
	leaq	200(%rsp), %rcx
	leaq	212(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	je	.LBB26_14
# %bb.15:
	cmpb	$1, g_blapo_profile(%rip)
	je	.LBB26_16
	jmp	.LBB26_18
.LBB26_14:
	movq	432(%rsp), %rax
	movq	416(%rsp), %rcx
	movl	%r15d, 140(%rsp)
	movq	%r12, 192(%rsp)
	movq	%rax, 184(%rsp)
	movq	%rdi, 176(%rsp)
	movq	%rcx, 168(%rsp)
	movq	%rsi, 160(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	176(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	184(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	192(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	140(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	296(%rsp), %rsi
	leaq	280(%rsp), %rdi
	leaq	152(%rsp), %r8
	leaq	144(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	152(%rsp), %rax
	movq	144(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	cmpb	$1, g_blapo_profile(%rip)
	jne	.LBB26_18
.LBB26_16:
	movq	g_blapo_ev+24(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
	testb	$1, g_blapo_profile(%rip)
	je	.LBB26_18
# %bb.17:
	movq	g_blapo_ev+104(%rip), %rcx
	xorl	%edx, %edx
	callq	hipEventRecord
.LBB26_18:
	nop
	.seh_startepilogue
	addq	$312, %rsp                      # imm = 0x138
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
	.def	"?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z";
	.scl	3;
	.type	32;
	.endef
	.p2align	4                               # -- Begin function ?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z
"?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z": # @"?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z"
.seh_proc "?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z"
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
	subq	$392, %rsp                      # imm = 0x188
	.seh_stackalloc 392
	.seh_endprologue
	movl	%r9d, %ebx
	movq	%r8, %rdi
	movq	%rdx, %rsi
	movl	592(%rsp), %r12d
	movl	584(%rsp), %r15d
	movq	576(%rsp), %r14
	movl	568(%rsp), %ebp
	movl	560(%rsp), %r13d
	testb	%cl, %cl
	je	.LBB27_3
# %bb.1:
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 348(%rsp)
	cmpl	%ebp, %ecx
	cmovgel	%ebp, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 356(%rsp)
	movl	%eax, 336(%rsp)
	movabsq	$4294967297, %rax               # imm = 0x100000001
	movq	%rax, 340(%rsp)
	leaq	336(%rsp), %rcx
	leaq	348(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB27_6
# %bb.2:
	movl	%r12d, 68(%rsp)
	movl	%r15d, 64(%rsp)
	movq	%r14, 168(%rsp)
	movl	%ebp, 60(%rsp)
	movl	%r13d, 56(%rsp)
	movq	552(%rsp), %rax
	movq	%rax, 160(%rsp)
	movq	544(%rsp), %rax
	movq	%rax, 152(%rsp)
	movq	536(%rsp), %rax
	movq	%rax, 144(%rsp)
	movq	528(%rsp), %rax
	movq	%rax, 136(%rsp)
	movq	520(%rsp), %rax
	movq	%rax, 128(%rsp)
	movq	512(%rsp), %rax
	movq	%rax, 120(%rsp)
	movq	504(%rsp), %rax
	movq	%rax, 112(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 104(%rsp)
	movl	%ebx, 52(%rsp)
	movq	%rdi, 96(%rsp)
	movq	%rsi, 88(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	136(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	152(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 272(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 280(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 288(%rsp)
	leaq	68(%rsp), %rax
	movq	%rax, 296(%rsp)
	leaq	376(%rsp), %rsi
	leaq	360(%rsp), %rdi
	leaq	80(%rsp), %r8
	leaq	72(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	80(%rsp), %rax
	movq	72(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rcx
	jmp	.LBB27_5
.LBB27_3:
	movl	g_blapo_workers(%rip), %eax
	testl	%eax, %eax
	movl	$512, %ecx                      # imm = 0x200
	cmovgl	%eax, %ecx
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 324(%rsp)
	cmpl	%ebp, %ecx
	cmovgel	%ebp, %ecx
	cmpl	$2, %ecx
	movl	$1, %eax
	cmovgel	%ecx, %eax
	movl	$1, 332(%rsp)
	movl	%eax, 312(%rsp)
	movabsq	$4294967297, %rax               # imm = 0x100000001
	movq	%rax, 316(%rsp)
	leaq	312(%rsp), %rcx
	leaq	324(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB27_6
# %bb.4:
	movl	%r12d, 68(%rsp)
	movl	%r15d, 64(%rsp)
	movq	%r14, 168(%rsp)
	movl	%ebp, 60(%rsp)
	movl	%r13d, 56(%rsp)
	movq	552(%rsp), %rax
	movq	%rax, 160(%rsp)
	movq	544(%rsp), %rax
	movq	%rax, 152(%rsp)
	movq	536(%rsp), %rax
	movq	%rax, 144(%rsp)
	movq	528(%rsp), %rax
	movq	%rax, 136(%rsp)
	movq	520(%rsp), %rax
	movq	%rax, 128(%rsp)
	movq	512(%rsp), %rax
	movq	%rax, 120(%rsp)
	movq	504(%rsp), %rax
	movq	%rax, 112(%rsp)
	movq	496(%rsp), %rax
	movq	%rax, 104(%rsp)
	movl	%ebx, 52(%rsp)
	movq	%rdi, 96(%rsp)
	movq	%rsi, 88(%rsp)
	leaq	88(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	52(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	112(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	120(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	128(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	136(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	144(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	152(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	56(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	60(%rsp), %rax
	movq	%rax, 272(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 280(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 288(%rsp)
	leaq	68(%rsp), %rax
	movq	%rax, 296(%rsp)
	leaq	376(%rsp), %rsi
	leaq	360(%rsp), %rdi
	leaq	80(%rsp), %r8
	leaq	72(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	80(%rsp), %rax
	movq	72(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rcx
.LBB27_5:
	leaq	176(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
.LBB27_6:
	nop
	.seh_startepilogue
	addq	$392, %rsp                      # imm = 0x188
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
	.def	snor_blapo_step_s_ine_lowlds;
	.scl	2;
	.type	32;
	.endef
	.globl	snor_blapo_step_s_ine_lowlds    # -- Begin function snor_blapo_step_s_ine_lowlds
	.p2align	4
snor_blapo_step_s_ine_lowlds:           # @snor_blapo_step_s_ine_lowlds
.seh_proc snor_blapo_step_s_ine_lowlds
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
	subq	$344, %rsp                      # imm = 0x158
	.seh_stackalloc 344
	movaps	%xmm7, 320(%rsp)                # 16-byte Spill
	.seh_savexmm %xmm7, 320
	movaps	%xmm6, 304(%rsp)                # 16-byte Spill
	.seh_savexmm %xmm6, 304
	.seh_endprologue
	movq	%r9, %rsi
	movq	%r8, %rdi
	movq	%rdx, %rbx
	movq	%rcx, %r14
	movups	472(%rsp), %xmm6
	movups	488(%rsp), %xmm7
	movl	528(%rsp), %r13d
	movl	520(%rsp), %ebp
	movl	552(%rsp), %r15d
	movl	$0, %r12d
	testl	%r15d, %r15d
	je	.LBB28_2
# %bb.1:
	movq	512(%rsp), %r12
.LBB28_2:
	movq	%r14, %rcx
	movq	%rbx, %rdx
	movl	%ebp, %r8d
	callq	"?gf_begin@@YAXPEB_JPEBHH@Z"
	movl	%r13d, 128(%rsp)
	movl	544(%rsp), %eax
	movl	%eax, 120(%rsp)
	movq	%rsi, 112(%rsp)
	movl	536(%rsp), %eax
	movl	%eax, 104(%rsp)
	movl	%r15d, 96(%rsp)
	movq	%r12, 88(%rsp)
	movq	504(%rsp), %rax
	movq	%rax, 80(%rsp)
	movups	%xmm7, 64(%rsp)
	movups	%xmm6, 48(%rsp)
	movq	456(%rsp), %r15
	movq	%r15, 40(%rsp)
	movq	%rdi, 32(%rsp)
	movb	$1, %cl
	movq	%r14, %rdx
	movq	%rbx, %r8
	movl	%ebp, %r9d
	callq	"?launch_s_fused_ine@@YAX_NPEB_JPEBHHPEBM3PEAM4442PEAXHH4HH@Z"
	movabsq	$4294967552, %rax               # imm = 0x100000100
	movq	%rax, 212(%rsp)
	movl	$1, 220(%rsp)
	movl	%r13d, 200(%rsp)
	movabsq	$4294967297, %rax               # imm = 0x100000001
	movq	%rax, 204(%rsp)
	leaq	200(%rsp), %rcx
	leaq	212(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	__hipPushCallConfiguration
	testl	%eax, %eax
	jne	.LBB28_4
# %bb.3:
	movq	464(%rsp), %rax
	movq	448(%rsp), %rcx
	movl	544(%rsp), %edx
	movl	%edx, 140(%rsp)
	movq	%r15, 192(%rsp)
	movq	%rax, 184(%rsp)
	movq	%rdi, 176(%rsp)
	movq	%rcx, 168(%rsp)
	movq	%rsi, 160(%rsp)
	leaq	160(%rsp), %rax
	movq	%rax, 224(%rsp)
	leaq	168(%rsp), %rax
	movq	%rax, 232(%rsp)
	leaq	176(%rsp), %rax
	movq	%rax, 240(%rsp)
	leaq	184(%rsp), %rax
	movq	%rax, 248(%rsp)
	leaq	192(%rsp), %rax
	movq	%rax, 256(%rsp)
	leaq	140(%rsp), %rax
	movq	%rax, 264(%rsp)
	leaq	288(%rsp), %rsi
	leaq	272(%rsp), %rdi
	leaq	152(%rsp), %r8
	leaq	144(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	152(%rsp), %rax
	movq	144(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rcx
	leaq	224(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
.LBB28_4:
	movaps	304(%rsp), %xmm6                # 16-byte Reload
	movaps	320(%rsp), %xmm7                # 16-byte Reload
	.seh_startepilogue
	addq	$344, %rsp                      # imm = 0x158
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
	.def	"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z";
	.scl	2;
	.type	32;
	.endef
	.section	.text,"xr",discard,"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.globl	"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z" # -- Begin function ??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z
	.p2align	4
"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z": # @"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
.seh_proc "??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$264, %rsp                      # imm = 0x108
	.seh_stackalloc 264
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
	leaq	320(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	328(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	336(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	344(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	352(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	360(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	368(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	376(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	384(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	392(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	400(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	408(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	248(%rsp), %rsi
	leaq	232(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$264, %rsp                      # imm = 0x108
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
                                        # -- End function
	.def	"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z";
	.scl	2;
	.type	32;
	.endef
	.section	.text,"xr",discard,"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.globl	"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z" # -- Begin function ??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z
	.p2align	4
"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z": # @"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
.seh_proc "??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
# %bb.0:
	pushq	%rsi
	.seh_pushreg %rsi
	pushq	%rdi
	.seh_pushreg %rdi
	subq	$264, %rsp                      # imm = 0x108
	.seh_stackalloc 264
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
	leaq	320(%rsp), %rax
	movq	%rax, 128(%rsp)
	leaq	328(%rsp), %rax
	movq	%rax, 136(%rsp)
	leaq	336(%rsp), %rax
	movq	%rax, 144(%rsp)
	leaq	344(%rsp), %rax
	movq	%rax, 152(%rsp)
	leaq	352(%rsp), %rax
	movq	%rax, 160(%rsp)
	leaq	360(%rsp), %rax
	movq	%rax, 168(%rsp)
	leaq	368(%rsp), %rax
	movq	%rax, 176(%rsp)
	leaq	376(%rsp), %rax
	movq	%rax, 184(%rsp)
	leaq	384(%rsp), %rax
	movq	%rax, 192(%rsp)
	leaq	392(%rsp), %rax
	movq	%rax, 200(%rsp)
	leaq	400(%rsp), %rax
	movq	%rax, 208(%rsp)
	leaq	408(%rsp), %rax
	movq	%rax, 216(%rsp)
	leaq	248(%rsp), %rsi
	leaq	232(%rsp), %rdi
	leaq	64(%rsp), %r8
	leaq	56(%rsp), %r9
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	callq	__hipPopCallConfiguration
	movq	64(%rsp), %rax
	movq	56(%rsp), %rcx
	movq	%rcx, 40(%rsp)
	movq	%rax, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rcx
	leaq	96(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rdi, %r8
	callq	hipLaunchKernel
	nop
	.seh_startepilogue
	addq	$264, %rsp                      # imm = 0x108
	popq	%rdi
	popq	%rsi
	.seh_endepilogue
	retq
	.seh_endproc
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
	movq	__hip_gpubin_handle_fe54c75df1fb6783(%rip), %rsi
	testq	%rsi, %rsi
	jne	.LBB33_2
# %bb.1:
	leaq	__hip_fatbin_wrapper(%rip), %rcx
	callq	__hipRegisterFatBinary
	movq	%rax, %rsi
	movq	%rax, __hip_gpubin_handle_fe54c75df1fb6783(%rip)
.LBB33_2:
	xorps	%xmm6, %xmm6
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_gf_reset@@YAXXZ"(%rip), %rdx
	leaq	.L__unnamed_1(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_gf_scan@@YAXPEB_JPEBHH@Z"(%rip), %rdx
	leaq	.L__unnamed_2(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_reset@@YAXPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_3(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_4(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_final@@YAXPEBM00PEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_5(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_6(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_7(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_group_d@@YAXPEBMPEAM1H@Z"(%rip), %rdx
	leaq	.L__unnamed_8(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_9(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"(%rip), %rdx
	leaq	.L__unnamed_10(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"(%rip), %rdx
	leaq	.L__unnamed_11(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"(%rip), %rdx
	leaq	.L__unnamed_12(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"(%rip), %rdx
	leaq	.L__unnamed_13(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rdx
	leaq	.L__unnamed_14(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movups	%xmm6, 56(%rsp)
	movups	%xmm6, 40(%rsp)
	movq	$0, 72(%rsp)
	movl	$-1, 32(%rsp)
	leaq	"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"(%rip), %rdx
	leaq	.L__unnamed_15(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterFunction
	movl	$0, 56(%rsp)
	movl	$0, 48(%rsp)
	movq	$4, 40(%rsp)
	movl	$0, 32(%rsp)
	leaq	"?g_blapo_gfinite@@3HA"(%rip), %rdx
	leaq	.L__unnamed_16(%rip), %r8
	movq	%rsi, %rcx
	movq	%r8, %r9
	callq	__hipRegisterVar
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
	movq	__hip_gpubin_handle_fe54c75df1fb6783(%rip), %rcx
	testq	%rcx, %rcx
	je	.LBB34_2
# %bb.1:
	callq	__hipUnregisterFatBinary
	movq	$0, __hip_gpubin_handle_fe54c75df1fb6783(%rip)
.LBB34_2:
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
	.lcomm	"?g_blapo_gfinite@@3HA",4,4     # @"?g_blapo_gfinite@@3HA"
	.section	.rdata,"dr"
	.globl	"?blapo_gf_reset@@YAXXZ"        # @"?blapo_gf_reset@@YAXXZ"
	.p2align	3, 0x0
"?blapo_gf_reset@@YAXXZ":
	.quad	"?__device_stub__blapo_gf_reset@@YAXXZ"

	.globl	"?blapo_gf_scan@@YAXPEB_JPEBHH@Z" # @"?blapo_gf_scan@@YAXPEB_JPEBHH@Z"
	.p2align	3, 0x0
"?blapo_gf_scan@@YAXPEB_JPEBHH@Z":
	.quad	"?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z"

	.lcomm	g_gf_enabled,1                  # @g_gf_enabled
	.lcomm	g_blapo_events_ready,1          # @g_blapo_events_ready
	.lcomm	g_blapo_ev,112,16               # @g_blapo_ev
	.lcomm	g_blapo_profile,1               # @g_blapo_profile
	.lcomm	g_blapo_profile_nk,4,4          # @g_blapo_profile_nk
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

	.globl	"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z" # @"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"
	.p2align	3, 0x0
"?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z":
	.quad	"?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"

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

	.section	.rdata,"dr",discard,"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.globl	"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z" # @"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.p2align	3, 0x0
"??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z":
	.quad	"??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"

	.section	.rdata,"dr",discard,"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.globl	"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z" # @"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.p2align	3, 0x0
"??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z":
	.quad	"??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"

	.section	.rdata,"dr"
.L__unnamed_1:                          # @0
	.asciz	"_Z14blapo_gf_resetv"

.L__unnamed_2:                          # @1
	.asciz	"_Z13blapo_gf_scanPKxPKii"

.L__unnamed_3:                          # @2
	.asciz	"_Z14blapo_rg_resetPfi"

.L__unnamed_4:                          # @3
	.asciz	"_Z13blapo_rg_tilePKxPKiiPfi"

.L__unnamed_5:                          # @4
	.asciz	"_Z14blapo_rg_finalPKfS0_S0_Pfi"

.L__unnamed_6:                          # @5
	.asciz	"_Z14blapo_rg_tiledPKxPKiS2_iPfi"

.L__unnamed_7:                          # @6
	.asciz	"_Z17blapo_block_statsPKxPKiiPKfS4_S4_S4_Pvii"

.L__unnamed_8:                          # @7
	.asciz	"_Z13blapo_group_dPKfPfS1_i"

.L__unnamed_9:                          # @8
	.asciz	"_Z12blapo_updatePKxPKiiPKfPvii"

.L__unnamed_10:                         # @9
	.asciz	"_Z17blapo_s_group_rmsPKxPKiiiPKfPfS4_S5_S2_Pi"

.L__unnamed_11:                         # @10
	.asciz	"_Z13blapo_s_fusedPKxPKiiPKfS4_PfS5_S5_S5_S2_Pvii"

.L__unnamed_12:                         # @11
	.asciz	"_Z16blapo_update_inePKxPKiiPKfPviiPfi"

.L__unnamed_13:                         # @12
	.asciz	"_Z16blapo_ine_reducePfPKfS1_S_S_i"

.L__unnamed_14:                         # @13
	.asciz	"_Z22blapo_s_fused_ine_implILb1EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii"

.L__unnamed_15:                         # @14
	.asciz	"_Z22blapo_s_fused_ine_implILb0EEvPKxPKiiPKfS5_PfS6_S6_S6_S3_PviiS6_ii"

.L__unnamed_16:                         # @15
	.asciz	"g_blapo_gfinite"

	.section	.hipFatBinSegment,"dr"
	.p2align	3, 0x0                          # @__hip_fatbin_wrapper
__hip_fatbin_wrapper:
	.long	1212764230                      # 0x48495046
	.long	1                               # 0x1
	.quad	__hip_fatbin_fe54c75df1fb6783
	.quad	0

	.lcomm	__hip_gpubin_handle_fe54c75df1fb6783,8,8 # @__hip_gpubin_handle_fe54c75df1fb6783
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
	.globl	__hip_cuid_fe54c75df1fb6783     # @__hip_cuid_fe54c75df1fb6783
__hip_cuid_fe54c75df1fb6783:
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
	.ascii	" /EXPORT:snor_blapo_finite_or"
	.ascii	" /EXPORT:snor_blapo_set_global_finite"
	.ascii	" /EXPORT:snor_blapo_set_profile"
	.ascii	" /EXPORT:snor_blapo_profile_get"
	.ascii	" /EXPORT:snor_blapo_version"
	.ascii	" /EXPORT:snor_blapo_abi_hash"
	.ascii	" /EXPORT:snor_blapo_step"
	.ascii	" /EXPORT:snor_blapo_step_s"
	.ascii	" /EXPORT:snor_blapo_ine_init"
	.ascii	" /EXPORT:snor_blapo_ine_init_tiled"
	.ascii	" /EXPORT:snor_blapo_step_ine"
	.ascii	" /EXPORT:snor_blapo_step_s_ine"
	.ascii	" /EXPORT:snor_blapo_step_s_ine_lowlds"
	.ascii	" /INCLUDE:\"?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A\""
	.ascii	" /INCLUDE:\"?id@?$numpunct@D@std@@2V0locale@2@A\""
	.addrsig
	.addrsig_sym "?__device_stub__blapo_gf_reset@@YAXXZ"
	.addrsig_sym "?__device_stub__blapo_gf_scan@@YAXPEB_JPEBHH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_reset@@YAXPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_final@@YAXPEBM00PEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_group_d@@YAXPEBMPEAM1H@Z"
	.addrsig_sym "?__device_stub__blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
	.addrsig_sym "?__device_stub__blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
	.addrsig_sym "?__device_stub__blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
	.addrsig_sym "?__device_stub__blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
	.addrsig_sym "??__E?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A@@YAXXZ"
	.addrsig_sym "??__E?id@?$numpunct@D@std@@2V0locale@2@A@@YAXXZ"
	.addrsig_sym "??$__device_stub__blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.addrsig_sym "??$__device_stub__blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.addrsig_sym __hip_module_ctor
	.addrsig_sym __hip_module_dtor
	.addrsig_sym "?g_blapo_gfinite@@3HA"
	.addrsig_sym "?blapo_gf_reset@@YAXXZ"
	.addrsig_sym "?blapo_gf_scan@@YAXPEB_JPEBHH@Z"
	.addrsig_sym g_blapo_ev
	.addrsig_sym "?blapo_rg_reset@@YAXPEAMH@Z"
	.addrsig_sym "?blapo_rg_tile@@YAXPEB_JPEBHHPEAMH@Z"
	.addrsig_sym "?blapo_rg_final@@YAXPEBM00PEAMH@Z"
	.addrsig_sym "?blapo_rg_tiled@@YAXPEB_JPEBH1HPEAMH@Z"
	.addrsig_sym "?blapo_block_stats@@YAXPEB_JPEBHHPEBM222PEAXHH@Z"
	.addrsig_sym "?blapo_group_d@@YAXPEBMPEAM1H@Z"
	.addrsig_sym "?blapo_update@@YAXPEB_JPEBHHPEBMPEAXHH@Z"
	.addrsig_sym "?blapo_s_group_rms@@YAXPEB_JPEBHHHPEBMPEAM231PEAH@Z"
	.addrsig_sym "?blapo_s_fused@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH@Z"
	.addrsig_sym "?blapo_update_ine@@YAXPEB_JPEBHHPEBMPEAXHHPEAMH@Z"
	.addrsig_sym "?blapo_ine_reduce@@YAXPEAMPEBM100H@Z"
	.addrsig_sym "?id@?$num_put@DV?$ostreambuf_iterator@DU?$char_traits@D@std@@@std@@@std@@2V0locale@2@A"
	.addrsig_sym "?id@?$numpunct@D@std@@2V0locale@2@A"
	.addrsig_sym "??$blapo_s_fused_ine_impl@$00@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.addrsig_sym "??$blapo_s_fused_ine_impl@$0A@@@YAXPEB_JPEBHHPEBM2PEAM3331PEAXHH3HH@Z"
	.addrsig_sym __hip_fatbin_fe54c75df1fb6783
	.addrsig_sym __hip_fatbin_wrapper
	.addrsig_sym __hip_cuid_fe54c75df1fb6783
	.globl	_fltused

# __CLANG_OFFLOAD_BUNDLE____END__ host-x86_64-pc-windows-msvc-
