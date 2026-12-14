#!/usr/bin/env bash
# 目标平台与基础系统修正。

apply_newland_wr8103_support() {
    # 此补丁只适用于指定 MTK 6.6 源码，避免影响其他设备的上游。
    case "${REPO_URL%.git}:$REPO_BRANCH" in
        https://github.com/Yuzhii0718/immortalwrt-mt798x-6.6-padavanonly:openwrt-24.10-6.6) ;;
        *) return 0 ;;
    esac

    local patch_file="$BASE_PATH/patches/002-mediatek-add-newland-nl-wr8103.patch"
    if [ ! -s "$patch_file" ]; then
        echo "错误：缺少 NL-WR8103 设备补丁：$patch_file" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$patch_file"; then
        git -C "$BUILD_DIR" apply "$patch_file" || return 1
        echo "已应用 Newland NL-WR8103 设备支持补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$patch_file" 2>/dev/null; then
        echo "源码已包含 Newland NL-WR8103 补丁，无需重复应用。"
    else
        echo "错误：NL-WR8103 补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # mt_wifi 源码中 ScanTab 只在 MWDS/DOT11K 下声明，但自动信道逻辑无条件使用，
    # 需在启用 MGMT_TXPWR_CTRL 后补上该声明修复。
    local scan_tab_patch="$BASE_PATH/patches/003-fix-mt-wifi-scan-tab.patch"
    if [ ! -s "$scan_tab_patch" ]; then
        echo "错误：缺少 mt_wifi ScanTab 修复补丁：$scan_tab_patch" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$scan_tab_patch"; then
        git -C "$BUILD_DIR" apply "$scan_tab_patch" || return 1
        echo "已应用 mt_wifi ScanTab 声明修复补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$scan_tab_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi ScanTab 声明修复，无需重复应用。"
    else
        echo "错误：mt_wifi ScanTab 修复补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # 内核 5.18+ 移除了 netif_rx_ni()，SNIFFER_RADIOTAP_SUPPORT 下会触发隐式声明错误。
    local netif_patch="$BASE_PATH/patches/004-fix-mt-wifi-netif-rx-ni.patch"
    if [ ! -s "$netif_patch" ]; then
        echo "错误：缺少 mt_wifi netif_rx 兼容性修复补丁：$netif_patch" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$netif_patch"; then
        git -C "$BUILD_DIR" apply "$netif_patch" || return 1
        echo "已应用 mt_wifi netif_rx 兼容性修复补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$netif_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi netif_rx 兼容性修复，无需重复应用。"
    else
        echo "错误：mt_wifi netif_rx 修复补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # CONFIG_WLAN_SERVICE 未启用时 net_adaption.h 不被包含，mt_cmd.c/mt_testmode.c
    # 使用的 GET_MAX_PATH 未定义；sniffer_radiotap.c 仍有 netif_rx_ni 调用。
    local macros_patch="$BASE_PATH/patches/005-fix-mt-wifi-missing-macros.patch"
    if [ ! -s "$macros_patch" ]; then
        echo "错误：缺少 mt_wifi 缺失宏修复补丁：$macros_patch" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$macros_patch"; then
        git -C "$BUILD_DIR" apply "$macros_patch" || return 1
        echo "已应用 mt_wifi 缺失宏修复补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$macros_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi 缺失宏修复，无需重复应用。"
    else
        echo "错误：mt_wifi 缺失宏修复补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # ate_agent.c 源码缺陷：set_ate_ru_info 非 WLAN_SERVICE 分支误用未定义的 pAd；
    # SetATE 中一处 check_txv() 调用缺少 band_idx 参数。
    local ate_patch="$BASE_PATH/patches/006-fix-mt-wifi-ate-agent.patch"
    if [ ! -s "$ate_patch" ]; then
        echo "错误：缺少 mt_wifi ate_agent 修复补丁：$ate_patch" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$ate_patch"; then
        git -C "$BUILD_DIR" apply "$ate_patch" || return 1
        echo "已应用 mt_wifi ate_agent 修复补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$ate_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi ate_agent 修复，无需重复应用。"
    else
        echo "错误：mt_wifi ate_agent 修复补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # CONFIG_WLAN_SERVICE 未启用时 net_adaption.h 不被包含，
    # testmode_ioctl.c 使用的 TEST_DBDC_BAND_NUM 未定义。
    local dbdc_patch="$BASE_PATH/patches/007-fix-mt-wifi-test-dbdc-band-num.patch"
    if [ ! -s "$dbdc_patch" ]; then
        echo "错误：缺少 mt_wifi TEST_DBDC_BAND_NUM 修复补丁：$dbdc_patch" >&2
        return 1
    fi

    if git -C "$BUILD_DIR" apply --check "$dbdc_patch"; then
        git -C "$BUILD_DIR" apply "$dbdc_patch" || return 1
        echo "已应用 mt_wifi TEST_DBDC_BAND_NUM 修复补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$dbdc_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi TEST_DBDC_BAND_NUM 修复，无需重复应用。"
    else
        echo "错误：mt_wifi TEST_DBDC_BAND_NUM 修复补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi

    # 上游 022-fix-saenguine.patch 在 sae.c 中新增 delete_saeinstance_entry()，
    # 并在 MacTableDeleteEntry() 中调用，却没有在 sae.h 中声明原型，
    # -Werror=implicit-function-declaration 会导致 mt_wifi 编译失败。
    local sae_patch="$BASE_PATH/patches/008-fix-mt-wifi-sae-instance-prototype.patch"
    local sae_header="$BUILD_DIR/package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/include/security/sae.h"
    if [ -f "$sae_header" ] && grep -q "delete_saeinstance_entry" "$sae_header"; then
        echo "源码已包含 mt_wifi SAE 实例清理函数声明，无需补丁。"
    elif [ ! -s "$sae_patch" ]; then
        echo "错误：缺少 mt_wifi SAE 实例清理函数声明补丁：$sae_patch" >&2
        return 1
    elif git -C "$BUILD_DIR" apply --check "$sae_patch"; then
        git -C "$BUILD_DIR" apply "$sae_patch" || return 1
        echo "已应用 mt_wifi SAE 实例清理函数声明补丁。"
    elif git -C "$BUILD_DIR" apply --reverse --check "$sae_patch" 2>/dev/null; then
        echo "源码已包含 mt_wifi SAE 实例清理函数声明，无需重复应用。"
    else
        echo "错误：mt_wifi SAE 实例清理函数声明补丁与当前源码不匹配，停止编译。" >&2
        return 1
    fi
}

remove_tweaked_packages() {
    local target_mk="$BUILD_DIR/include/target.mk"
    if [ -f "$target_mk" ]; then
        if grep -q "^DEFAULT_PACKAGES += \$(DEFAULT_PACKAGES.tweak)" "$target_mk"; then
            sed -i 's/DEFAULT_PACKAGES += $(DEFAULT_PACKAGES.tweak)/# DEFAULT_PACKAGES += $(DEFAULT_PACKAGES.tweak)/g' "$target_mk"
        fi
    fi
}

change_dnsmasq2full() {
    if ! grep -q "dnsmasq-full" "$BUILD_DIR/include/target.mk"; then
        sed -i 's/dnsmasq/dnsmasq-full/g' "$BUILD_DIR/include/target.mk"
    fi
}

fix_mk_def_depends() {
    sed -i 's/libustream-mbedtls/libustream-openssl/g' $BUILD_DIR/include/target.mk 2>/dev/null
    if [ -f $BUILD_DIR/target/linux/qualcommax/Makefile ]; then
        sed -i 's/wpad-openssl/wpad-mesh-openssl/g' $BUILD_DIR/target/linux/qualcommax/Makefile
    fi
}

fix_kconfig_recursive_dependency() {
    local file="$BUILD_DIR/scripts/package-metadata.pl"
    if [ -f "$file" ]; then
        sed -i 's/<PACKAGE_\$pkgname/!=y/g' "$file"
        echo "已修复 package-metadata.pl 的 Kconfig 递归依赖生成逻辑。"
    fi
}

update_default_lan_addr() {
    local CFG_PATH="$BUILD_DIR/package/base-files/files/bin/config_generate"
    if [ -f $CFG_PATH ]; then
        sed -i 's/192\.168\.[0-9]*\.[0-9]*/'$LAN_ADDR'/g' $CFG_PATH
    fi
}

remove_something_nss_kmod() {
    local ipq_mk_path="$BUILD_DIR/target/linux/qualcommax/Makefile"
    local target_mks=("$BUILD_DIR/target/linux/qualcommax/ipq60xx/target.mk" "$BUILD_DIR/target/linux/qualcommax/ipq807x/target.mk")

    for target_mk in "${target_mks[@]}"; do
        if [ -f "$target_mk" ]; then
            sed -i 's/kmod-qca-nss-crypto//g' "$target_mk"
        fi
    done

    if [ -f "$ipq_mk_path" ]; then
        sed -i '/kmod-qca-nss-drv-eogremgr/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-gre/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-map-t/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-match/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-mirror/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-tun6rd/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-tunipip6/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-vxlanmgr/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-drv-wifi-meshmgr/d' "$ipq_mk_path"
        sed -i '/kmod-qca-nss-macsec/d' "$ipq_mk_path"

        sed -i 's/automount //g' "$ipq_mk_path"
        sed -i 's/cpufreq //g' "$ipq_mk_path"
    fi
}

update_affinity_script() {
    if is_vikingyfy_owrt_build; then
        echo "保留 VIKINGYFY owrt 原生 IRQ affinity。"
        return 0
    fi

    local affinity_script_dir="$BUILD_DIR/target/linux/qualcommax"

    if [ -d "$affinity_script_dir" ]; then
        find "$affinity_script_dir" -name "set-irq-affinity" -exec rm -f {} \;
        find "$affinity_script_dir" -name "smp_affinity" -exec rm -f {} \;
        install -Dm755 "$BASE_PATH/files/init.d/smp_affinity" "$affinity_script_dir/base-files/etc/init.d/smp_affinity"
    fi
}

update_ath11k_fw() {
    local makefile="$BUILD_DIR/package/firmware/ath11k-firmware/Makefile"
    local ipq60_target="$BUILD_DIR/target/linux/qualcommax/ipq60xx/target.mk"
    local ipq807_target="$BUILD_DIR/target/linux/qualcommax/ipq807x/target.mk"

    # The recipe is SoC-specific rather than PPE-specific; use the updated owrt source for all builds.
    local url="https://raw.githubusercontent.com/VIKINGYFY/immortalwrt/refs/heads/owrt/package/firmware/ath11k-firmware/Makefile"

    if [ -d "$(dirname "$makefile")" ]; then
        echo "正在更新 ath11k-firmware Makefile..."
        (
            new_mk=$(mktemp) || exit 1
            trap 'rm -f "$new_mk"' EXIT
            trap 'exit 1' HUP INT TERM
            if ! curl_retry -fsSL -o "$new_mk" "$url"; then
                echo "错误：从 $url 下载 ath11k-firmware Makefile 失败" >&2
                exit 1
            fi
            if [ ! -s "$new_mk" ]; then
                echo "错误：下载的 ath11k-firmware Makefile 为空文件" >&2
                exit 1
            fi
            chmod --reference="$makefile" "$new_mk" || exit 1
            mv -f "$new_mk" "$makefile" || exit 1
        ) || return 1

        if [ -f "$ipq60_target" ]; then
            sed -i 's/ath11k-firmware-ipq6018\([^-[:alnum:]_]\|$\)/ath11k-firmware-ipq6018-ddwrt\1/g' "$ipq60_target"
        fi

        if [ -f "$ipq807_target" ]; then
            sed -i 's/ath11k-firmware-ipq8074\([^-[:alnum:]_]\|$\)/ath11k-firmware-ipq8074-ddwrt\1/g' "$ipq807_target"
        fi

        if [ -f "$ipq60_target" ] || [ -f "$ipq807_target" ]; then
            echo "已同步 ipq60xx/ipq807x ath11k 固件依赖为 ddwrt 包名。"
        fi
    fi
}

change_cpuusage() {
    local luci_rpc_path="$BUILD_DIR/feeds/luci/modules/luci-base/root/usr/share/rpcd/ucode/luci"
    local qualcommax_sbin_dir="$BUILD_DIR/target/linux/qualcommax/base-files/sbin"
    local filogic_sbin_dir="$BUILD_DIR/target/linux/mediatek/filogic/base-files/sbin"
    local cpuusage_script_command="/sbin/cpuusage"
    local ppe_aware_build=0

    if is_vikingyfy_owrt_build; then
        cpuusage_script_command="/sbin/cpuusage --ppe-nss"
        ppe_aware_build=1
    fi

    if [ -f "$luci_rpc_path" ]; then
        sed -i "s#const fd = popen('top -n1 | awk \\\'/^CPU/ {printf(\"%d%\", 100 - \$8)}\\\'')#const cpuUsageCommand = access('/sbin/cpuusage') ? '${cpuusage_script_command}' : 'top -n1 | awk \\\'/^CPU/ {printf(\"%d%\", 100 - \$8)}\\\''#g" "$luci_rpc_path"
        sed -i '/cpuUsageCommand/a \\t\t\tconst fd = popen(cpuUsageCommand);' "$luci_rpc_path"
        if [ "$ppe_aware_build" = "1" ] &&
            ! grep -Fq "const cpuUsageCommand = access('/sbin/cpuusage') ? '$cpuusage_script_command'" "$luci_rpc_path"; then
            echo "错误：VIKINGYFY LuCI getCPUUsage 未接入 PPE/NSS cpuusage 脚本。" >&2
            return 1
        fi
    elif [ "$ppe_aware_build" = "1" ]; then
        echo "错误：VIKINGYFY 构建缺少 LuCI cpuusage RPC 源文件：$luci_rpc_path" >&2
        return 1
    fi

    local old_script_path="$BUILD_DIR/package/base-files/files/sbin/cpuusage"
    if [ -f "$old_script_path" ]; then
        rm -f "$old_script_path"
    fi

    if [ -d "$BUILD_DIR/target/linux/qualcommax" ]; then
        install -Dm755 "$BASE_PATH/files/sbin/cpuusage" "$qualcommax_sbin_dir/cpuusage"
    fi
    if [ -d "$BUILD_DIR/target/linux/mediatek" ]; then
        install -Dm755 "$BASE_PATH/files/sbin/hnatusage" "$filogic_sbin_dir/cpuusage"
    fi
}

update_nss_pbuf_performance() {
    local pbuf_path="$BUILD_DIR/package/kernel/mac80211/files/pbuf.uci"
    if [ -d "$(dirname "$pbuf_path")" ] && [ -f $pbuf_path ]; then
        sed -i "s/auto_scale '1'/auto_scale 'off'/g" $pbuf_path
        sed -i "s/scaling_governor 'performance'/scaling_governor 'schedutil'/g" $pbuf_path
    fi
}

update_nss_diag() {
    local file="$BUILD_DIR/package/kernel/mac80211/files/nss_diag.sh"
    if [ -d "$(dirname "$file")" ] && [ -f "$file" ]; then
        \rm -f "$file"
        install -Dm755 "$BASE_PATH/files/sbin/nss_diag.sh" "$file"
    fi
}

update_dnsmasq_conf() {
    local file="$BUILD_DIR/package/network/services/dnsmasq/files/dhcp.conf"
    if [ -d "$(dirname "$file")" ] && [ -f "$file" ]; then
        sed -i '/dns_redirect/d' "$file"
    fi
}

add_backup_info_to_sysupgrade() {
    local conf_path="$BUILD_DIR/package/base-files/files/etc/sysupgrade.conf"

    if [ -f "$conf_path" ]; then
        cat >"$conf_path" <<'EOF'
/etc/AdGuardHome.yaml
/etc/easytier
/etc/lucky/
EOF
    fi
}

set_custom_task() {
    local sh_dir="$BUILD_DIR/package/base-files/files/etc/init.d"
    cat <<'EOF' >"$sh_dir/custom_task"
#!/bin/sh /etc/rc.common
START=99

boot() {
    sed -i '/drop_caches/d' /etc/crontabs/root
    echo "15 3 * * * sync && echo 3 > /proc/sys/vm/drop_caches" >>/etc/crontabs/root

    sed -i '/wireguard_watchdog/d' /etc/crontabs/root

    local wg_ifname=$(wg show | awk '/interface/ {print $2}')

    if [ -n "$wg_ifname" ]; then
        echo "*/15 * * * * /usr/bin/wireguard_watchdog" >>/etc/crontabs/root
        uci set system.@system[0].cronloglevel='9'
        uci commit system
        /etc/init.d/cron restart
    fi

    crontab /etc/crontabs/root
}
EOF
    chmod +x "$sh_dir/custom_task"
}

fix_openssl_ktls() {
    local config_in="$BUILD_DIR/package/libs/openssl/Config.in"
    if [ -f "$config_in" ]; then
        echo "正在更新 OpenSSL kTLS 配置..."
        sed -i 's/select PACKAGE_kmod-tls/depends on PACKAGE_kmod-tls/g' "$config_in"
        sed -i '/depends on PACKAGE_kmod-tls/a\\tdefault y if PACKAGE_kmod-tls' "$config_in"
    fi
}

fix_opkg_check() {
    local patch_file="$BASE_PATH/patches/001-fix-provides-version-parsing.patch"
    local opkg_dir="$BUILD_DIR/package/system/opkg"
    if [ -f "$patch_file" ]; then
        install -Dm644 "$patch_file" "$opkg_dir/patches/001-fix-provides-version-parsing.patch"
    fi
}
