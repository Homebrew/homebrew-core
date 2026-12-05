class Frr < Formula
  include Language::Python::Shebang

  desc "FRRouting, IP routing protocol suite: BGP, OSPF, IS-IS, RIP, PIM, BFD and more"
  homepage "https://frrouting.org/"
  url "https://github.com/FRRouting/frr/archive/8dcfac5af23e82114ae63141dac1b8d0073e4715.tar.gz"
  version "10.9-pre20261205"
  sha256 "ce7491fe3595e0ff2b487e2a47e9b3e4592fcd67886fc6f00238d6d86a428d6e"
  license "GPL-2.0-or-later"
  head "https://github.com/FRRouting/frr.git", branch: "master"

  livecheck do
    url :head
    regex(/^frr[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "bison" => :build # bison 2.3 of macOS is too old
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "c-ares"
  depends_on "json-c"
  depends_on "libssh"
  depends_on "libyang"
  depends_on "openssl@4"
  depends_on "python@3.15"
  depends_on "readline"
  depends_on "rtrlib"

  uses_from_macos "flex" => :build
  uses_from_macos "libxcrypt"
  uses_from_macos "net-snmp"

  on_linux do
    depends_on "elfutils"
    depends_on "libcap"
  end

  deny_network_access! [:build, :postinstall]

  def install
    ENV.prepend_path "PATH", formula_opt_bin("bison")
    # the libyang bottle has no libyang.pc
    ENV["LIBYANG_CFLAGS"] = "-I#{formula_opt_include("libyang")}"
    ENV["LIBYANG_LIBS"] = "-L#{formula_opt_lib("libyang")} -lyang"
    if OS.mac?
      # the net-snmp-config of macOS prints the flags of its own build
      ENV["SNMP_CFLAGS"] = "-DNETSNMP_ENABLE_IPV6"
      ENV["SNMP_LIBS"] = "-lnetsnmpmibs -lnetsnmpagent -lnetsnmp"
      # workaround until FRRouting/frr#24689 is merged
      ENV.append "CPPFLAGS", "-DRONLY=NETSNMP_OLDAPI_RONLY -DRWRITE=NETSNMP_OLDAPI_RWRITE"
    end

    args = %W[
      --sysconfdir=#{etc}
      --localstatedir=#{var}
      --runstatedir=#{var}/run
      --with-yangmodelsdir=#{pkgshare}/yang
      --enable-user=frr
      --enable-group=frr
      --enable-sharpd
      --enable-snmp
      --enable-rpki
      --with-crypto=openssl
      --disable-doc
      PYTHON=#{formula_opt_bin("python@3.15")}/python3.15
    ]

    system "./bootstrap.sh"
    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"

    rewrite_shebang detected_python_shebang(use_python_from_path: false), *sbin.glob("*.py")

    inreplace "tools/etc/frr/daemons",
              "#\n#frr_global_options=\"\"",
              "# Homebrew: the frr service passes -u and -g in it, append to it.\n#\n" \
              "#frr_global_options=\"$frr_global_options\""
    etc_files = %w[daemons frr.conf vtysh.conf support_bundle_commands.conf]
    (etc/"frr").install etc_files.map { |f| "tools/etc/frr/#{f}" }

    owner = OS.mac? ? "stat -f %Su" : "stat -c %U"
    (libexec/"frr-service").write <<~EOS
      #!/bin/bash
      # Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>
      #
      # FRR as a Homebrew service: frrinit.sh starts the daemons enabled in
      # #{etc}/frr/daemons, this script stays up while watchfrr runs, and
      # stops them when the service is stopped.
      #
      # Starting needs root. The daemons then drop root for the frr account when
      # it exists (sudo frr-account create), else for the owner of #{etc}/frr.

      SBIN="#{opt_sbin}"
      CONF="#{etc}/frr"
      RUNDIR="#{var}/run/frr"
      LOGDIR="#{var}/log/frr"
      STATEDIR="#{var}/lib/frr"

      if [ "$(id -u)" -ne 0 ]; then
        echo "FRR needs root to start: sudo brew services start frr" >&2
        exit 1
      fi

      if id -u frr >/dev/null 2>&1; then
        user=frr
        mode=0750
      else
        user="$(#{owner} "$CONF")"
        mode=0700
        echo "no frr account, the daemons run as $user (sudo frr-account create)"
      fi
      group="$(id -gn "$user")"

      umask 022
      mkdir -p "$RUNDIR" "$LOGDIR" "$STATEDIR"
      chown "$user:$group" "$RUNDIR" "$LOGDIR" "$STATEDIR"
      chmod "$mode" "$RUNDIR" "$LOGDIR" "$STATEDIR"

      # frrcommon.sh adds these options to every daemon, and watchfrr passes
      # the environment on when it restarts one
      export frr_global_options="-u $user -g $group"

      stop() {
        "$SBIN/frrinit.sh" stop
        exit 0
      }
      trap stop TERM INT

      "$SBIN/frrinit.sh" start || exit 1

      while pid="$(cat "$RUNDIR/watchfrr.pid" 2>/dev/null)" &&
        kill -0 "$pid" 2>/dev/null; do
        sleep 10 &
        wait $!
      done
      echo "watchfrr is gone, restarting FRR" >&2
      "$SBIN/frrinit.sh" stop
      exit 1
    EOS

    account = if OS.mac?
      <<~EOS
        # like the macOS service accounts: _frr, also known as frr
        free_id() {
          local id
          for id in $(seq 300 499); do
            if [ -z "$(dscl . -search /Users UniqueID "$id")" ] &&
              [ -z "$(dscl . -search /Groups PrimaryGroupID "$id")" ]; then
              echo "$id"
              return 0
            fi
          done
          echo "no free id between 300 and 499" >&2
          return 1
        }

        create_account() {
          local id
          id="$(free_id)"
          dscl . -create /Groups/_frr PrimaryGroupID "$id"
          dscl . -append /Groups/_frr RecordName frr
          dscl . -create /Groups/_frr RealName "FRRouting"
          dscl . -create /Groups/_frr Password "*"
          dscl . -create /Users/_frr UniqueID "$id"
          dscl . -create /Users/_frr PrimaryGroupID "$id"
          dscl . -append /Users/_frr RecordName frr
          dscl . -create /Users/_frr RealName "FRRouting"
          dscl . -create /Users/_frr NFSHomeDirectory /var/empty
          dscl . -create /Users/_frr UserShell /usr/bin/false
          dscl . -create /Users/_frr Password "*"
          dscl . -create /Users/_frr IsHidden 1
        }

        join_group() {
          dseditgroup -o edit -a "$1" -t user _frr
        }

        delete_account() {
          dscl . -delete /Users/_frr 2>/dev/null || true
          dscl . -delete /Groups/_frr 2>/dev/null || true
        }
      EOS
    else
      <<~EOS
        create_account() {
          useradd --system --user-group --no-create-home --home-dir /nonexistent \\
            --shell /usr/sbin/nologin --comment FRRouting frr
        }

        join_group() {
          usermod -a -G frr "$1"
        }

        delete_account() {
          userdel frr 2>/dev/null || true
          groupdel frr 2>/dev/null || true
        }
      EOS
    end

    (sbin/"frr-account").write <<~EOS
      #!/bin/bash
      # Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>
      #
      # Create or delete the frr account that the FRR daemons drop root for,
      # without login. The admin running it with sudo joins the frr group, to
      # use vtysh without sudo.
      #
      # Usage: sudo frr-account [create|delete]

      set -eu

      usage() {
        echo "usage: sudo $(basename "$0") [create|delete]" >&2
        exit 1
      }

      [ "$(id -u)" -eq 0 ] || usage

      #{account}
      case "${1:-create}" in
      create)
        if id -u frr >/dev/null 2>&1; then
          echo "the frr account exists already"
          exit 0
        fi
        create_account
        if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
          join_group "$SUDO_USER"
          echo "$SUDO_USER joined the frr group: log in again to use vtysh without sudo"
        fi
        echo "created the frr account: restart FRR to use it"
        ;;
      delete)
        delete_account
        echo "deleted the frr account"
        ;;
      *)
        usage
        ;;
      esac
    EOS
    chmod 0755, [libexec/"frr-service", sbin/"frr-account"]
  end

  post_install_steps do
    mkdir_p "run/frr", base: :var
    mkdir_p "log/frr", base: :var
    mkdir_p "lib/frr", base: :var
  end

  def caveats
    <<~EOS
      Starting FRR needs an admin:
        sudo brew services start frr
      The daemons then drop root for the frr account if it exists, else for
      the owner of #{etc}/frr. To create the frr account once, as an admin:
        sudo #{opt_sbin}/frr-account create

      Enable daemons in #{etc}/frr/daemons and configure them in
      #{etc}/frr/frr.conf, or with vtysh: sudo vtysh, or vtysh as a member of
      the frr group (or as the owner of #{etc}/frr without the frr account).
    EOS
  end

  service do
    run opt_libexec/"frr-service"
    require_root true
    keep_alive true
    log_path var/"log/frr/service.log"
    error_log_path var/"log/frr/service.log"
  end

  test do
    port = free_port
    (testpath/"bgpd.conf").write <<~EOS
      router bgp 65001
       bgp router-id 192.0.2.1
       neighbor 192.0.2.2 remote-as 65002
      !
    EOS
    touch testpath/"vtysh.conf"
    pid = spawn sbin/"bgpd", "-n", "-S", "-l", "127.0.0.1", "-p", port.to_s, "-P", "0", "--limit-fds", "1024",
                "--vty_socket", testpath, "-i", testpath/"bgpd.pid", "-f", testpath/"bgpd.conf"
    begin
      sleep 3
      output = shell_output("#{bin}/vtysh --vty_socket #{testpath} --config_dir #{testpath} " \
                            "-d bgpd -c 'show bgp summary'")
      assert_match "65001", output
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
    assert_match "zebra version", shell_output("#{sbin}/zebra --version")
  end
end
