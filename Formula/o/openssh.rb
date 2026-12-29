class Openssh < Formula
  desc "OpenBSD freely-licensed SSH connectivity tools"
  homepage "https://www.openssh.com/"
  url "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  mirror "https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  version "10.7p2"
  sha256 "16f91007ae0b9730bafaa2d5f2ecf085e03e815d2c4283c325b4bfbb20d12460"
  license "SSH-OpenSSH"
  compatibility_version 1

  livecheck do
    url "https://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/"
    regex(/href=.*?openssh[._-]v?(\d+(?:\.\d+)+(?:p\d+)?)\.t/i)
  end

  bottle do
    manifest_sha256 "3a40a2c2ea5222051763fd69c438c9e5e8c9181307b0852dada0385e12b7a3c0"
    sha256 arm64_golden_gate: "5c971b6be87b61cd8aea068f06fd0b5150e55ba0404b59cd2e0c6a2b2b1bb76f"
    sha256 arm64_tahoe:       "f6d0cf28a84330c767bc1c18b89ab71d8f97885a6afa1723b99d688737733844"
    sha256 arm64_sequoia:     "86f9502a51a4922f99de17994228e1aa1e40c12188de7c19324d048b7d3c0e8b"
    sha256 arm64_linux:       "f01f783795f13b26bcbac6040ef6986b4d85bfd80eca7a26271e327ef8214e28"
    sha256 x86_64_linux:      "4d8a26a8c0e624edbc8b129413a34df08f7504e24fe5b2dbf841319e391f6686"
  end

  head do
    url "https://github.com/openssh/openssh-portable.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  # Please don't resubmit the keychain patch option. It will never be accepted.
  # https://archive.is/hSB6d#10%25

  depends_on "pkgconf" => :build
  depends_on "ldns"
  depends_on "libfido2"
  depends_on "openssl@4"

  uses_from_macos "mandoc" => :build
  uses_from_macos "lsof" => :test
  uses_from_macos "krb5"
  uses_from_macos "libedit"
  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "linux-pam"
    depends_on "zlib-ng-compat"
  end

  resource "com.openssh.sshd.sb" do
    url "https://raw.githubusercontent.com/apple-oss-distributions/OpenSSH/OpenSSH-268.100.4/com.openssh.sshd.sb"
    sha256 "a273f86360ea5da3910cfa4c118be931d10904267605cdd4b2055ced3a829774"
  end

  allow_network_access! :test

  def install
    ENV.append "CPPFLAGS", "-D__APPLE_SANDBOX_NAMED_EXTERNAL__" if OS.mac?

    system "autoreconf", "--force", "--install", "--verbose" if build.head?

    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --sysconfdir=#{etc}/ssh
      --with-ldns
      --with-libedit
      --with-kerberos5
      --with-pam
      --with-ssl-dir=#{openssl_prefix}
      --with-security-key-builtin
    ]

    args << "--with-privsep-path=#{var}/lib/sshd" if OS.linux?

    system "./configure", *args, *std_configure_args
    system "make"

    # Don't hardcode Cellar paths in configuration files
    inreplace "sshd_config.out", prefix, opt_prefix

    ENV.deparallelize
    system "make", "install-nokeys"

    # This was removed by upstream with very little announcement and has
    # potential to break scripts, so recreate it for now.
    # Debian have done the same thing.
    bin.install_symlink bin/"ssh" => "slogin"

    buildpath.install resource("com.openssh.sshd.sb")
    (etc/"ssh").install "com.openssh.sshd.sb" => "org.openssh.sshd.sb"
  end

  post_install_steps do
    unless_path_exists "lib/openssh/host-keys-migrated-v1", base: :var do
      mkdir_p "lib/openssh/host-keys-backup", base: :var
      set_permissions "lib/openssh/host-keys-backup", "0700", base: :var, recursive: false
      if_path_exists "ssh/ssh_host_dsa_key", base: :etc do
        move "ssh/ssh_host_dsa_key", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_dsa_key.pub", base: :etc do
        move "ssh/ssh_host_dsa_key.pub", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_ecdsa_key", base: :etc do
        move "ssh/ssh_host_ecdsa_key", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_ecdsa_key.pub", base: :etc do
        move "ssh/ssh_host_ecdsa_key.pub", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_ed25519_key", base: :etc do
        move "ssh/ssh_host_ed25519_key", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_ed25519_key.pub", base: :etc do
        move "ssh/ssh_host_ed25519_key.pub", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_mldsa44_ed25519_key", base: :etc do
        move "ssh/ssh_host_mldsa44_ed25519_key", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_mldsa44_ed25519_key.pub", base: :etc do
        move "ssh/ssh_host_mldsa44_ed25519_key.pub", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_rsa_key", base: :etc do
        move "ssh/ssh_host_rsa_key", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      if_path_exists "ssh/ssh_host_rsa_key.pub", base: :etc do
        move "ssh/ssh_host_rsa_key.pub", "lib/openssh/host-keys-backup",
             source_base: :etc, target_base: :var, overwrite: false
      end
      touch "lib/openssh/host-keys-migrated-v1", base: :var
    end

    # create unique host keys
    run "ssh-keygen", args: ["-A"], base: :bin
  end

  def caveats
    <<~EOS
      Default host keys in #{etc}/ssh are regenerated once to replace keys
      previously distributed in bottles. This also replaces locally generated keys.

      Previous host keys are backed up in:
        #{var}/lib/openssh/host-keys-backup
      Restore them only if you generated them yourself.

      Restart any running Homebrew sshd to use the new host keys.
      SSH clients may report changed host keys. Verify the new fingerprints
      before updating their known_hosts entries.
    EOS
  end

  test do
    assert_empty (bottle_prefix/"etc/ssh").glob("ssh_host_*")

    (etc/"ssh").find do |pn|
      next unless pn.file?

      refute_match HOMEBREW_CELLAR.to_s, pn.read
    end

    assert_match "OpenSSH_", shell_output("#{bin}/ssh -V 2>&1")

    port = free_port
    with_test_process(sbin/"sshd", "-D", "-p", port.to_s) do
      sleep 2
      assert_match "sshd", shell_output("lsof -i :#{port}")
    end
  end
end
