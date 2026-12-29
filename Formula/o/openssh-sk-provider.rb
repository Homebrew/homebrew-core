class OpensshSkProvider < Formula
  desc "Standalone FIDO2 SecurityKeyProvider (sk-libfido2) for the system OpenSSH"
  homepage "https://www.openssh.com/"
  url "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  mirror "https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  version "10.7p2"
  sha256 "16f91007ae0b9730bafaa2d5f2ecf085e03e815d2c4283c325b4bfbb20d12460"
  license "SSH-OpenSSH"

  livecheck do
    formula "openssh"
  end

  bottle do
    manifest_sha256 "fe850a62768079c4e3912d1256677b2b78ca9ffb1910875a4e16465102ffa31f"
    sha256 cellar: :any, arm64_golden_gate: "fd3dc96d2deeac7acd393ae1d449893d4f7e2a12b603b6026ea9cb349956b0a1"
    sha256 cellar: :any, arm64_tahoe:       "e37bae52a8eddf1e2ddfc10908355fdb821b8248d590dbccbff1efe306926564"
    sha256 cellar: :any, arm64_sequoia:     "66ccc45fb6ca6afe486ee27e901bf37239d860c7d62e3a011ca965cd162cf9c1"
  end

  head do
    url "https://github.com/openssh/openssh-portable.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libfido2"
  depends_on :macos
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--with-ssl-dir=#{openssl_prefix}",
                          "--with-security-key-standalone",
                          *std_configure_args
    # Only export the SecurityKeyProvider API, not the bundled libssh/openbsd-compat symbols
    inreplace "Makefile", "-DSK_STANDALONE $(PICFLAG)",
                          "-DSK_STANDALONE $(PICFLAG) -Wl,-dead_strip,-exported_symbol,'_sk_*'"
    system "make", "sk-libfido2.dylib"
    lib.install "sk-libfido2.dylib"
  end

  def caveats
    <<~EOS
      To make the system ssh use this provider, add to the `Host *` block in ~/.ssh/config:
        SecurityKeyProvider #{opt_lib}/sk-libfido2.dylib

      ssh-keygen and ssh-add don't read ~/.ssh/config, so also add to your shell profile:
        export SSH_SK_PROVIDER="#{opt_lib}/sk-libfido2.dylib"

      The system ssh-agent only allows providers under /usr/lib and /usr/local/lib, so it
      won't hold keys that use this provider. To use an agent, run your own with e.g.:
        ssh-agent -P "#{HOMEBREW_CELLAR}/#{name}/*/lib/*"
    EOS
  end

  test do
    (testpath/"test.c").write <<~C
      #include <dlfcn.h>
      #include <stdint.h>
      #include <stdio.h>

      int main(void) {
        void *h = dlopen("#{lib}/sk-libfido2.dylib", RTLD_NOW);
        if (h == NULL) { fprintf(stderr, "%s\\n", dlerror()); return 1; }
        uint32_t (*sk_api_version)(void) = (uint32_t (*)(void))dlsym(h, "sk_api_version");
        if (sk_api_version == NULL) return 1;
        printf("0x%08x\\n", sk_api_version());
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test"
    assert_match(/^0x[0-9a-f]{8}$/, shell_output("./test"))

    exported = shell_output("nm -gU #{lib}/sk-libfido2.dylib").lines.map { |line| line.split.last }
    assert_equal %w[_sk_api_version _sk_enroll _sk_load_resident_keys _sk_sign], exported.sort
  end
end
