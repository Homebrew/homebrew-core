class Ht < Formula
  desc "Viewer/editor/analyzer for executables"
  homepage "https://hte.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/hte/ht-source/ht-2.1.0.tar.bz2"
  sha256 "31f5e8e2ca7f85d40bb18ef518bf1a105a6f602918a0755bc649f3f407b75d70"
  license "GPL-2.0-only"

  bottle do
    rebuild 4
    manifest_sha256 "56d6271c943e01de5f455bc1b1bb49b657fc63c8b2e63a2e21c58955c99417ce"
    sha256 cellar: :any, arm64_golden_gate: "76f44a86e483088f5f002b1dc3617cda39f6482d79bad7119efca247162826cb"
    sha256 cellar: :any, arm64_tahoe:       "742708967e9cc6331c0f3a79f7d788ff63a148abb06dffde26980dbdb74c2cde"
    sha256 cellar: :any, arm64_sequoia:     "96f795ddaddc643eb03a7e7b0fe604cfcc0bf4f2a2c049d8f1464292f0a54465"
    sha256 cellar: :any, arm64_linux:       "1d2bd49c6a1702d3b8de6d440c3c921851e0fd75aad1d276dec647c8c0fc6264"
    sha256 cellar: :any, x86_64_linux:      "d5fe75f7516221e6bc80added9035d88d766bd965771aca8bbefec66b3491e94"
  end

  depends_on "lzo"

  uses_from_macos "ncurses"

  conflicts_with "texlive", because: "both install `ht` binaries"

  # Apply commit from open PR to work around build failure on Apple Silicon
  # ld: building fixups: pointer not aligned at _coff_characteristics+0x1
  patch do
    on_macos do
      url "https://github.com/sebastianbiallas/ht/commit/a721310665267655d37d9e80db5234d2a7731895.patch?full_index=1"
      sha256 "def983c542112d66f472a4a32323948f812bdd30bb1aa54abc5cb5b3ffef1752"
      type :unofficial
      resolves "https://github.com/sebastianbiallas/ht/pull/31"
    end
  end

  # Fix C++11 compatibility issues
  patch do
    url "https://github.com/sebastianbiallas/ht/commit/e52dfb86aa2c370d7d1ac2e046a4b9babc93bac9.patch?full_index=1"
    sha256 "0119c3973d2cc4ac56c7f28061ce0426eab169695ae7b81e1514f9347740ab26"
    type :backport
  end

  deny_network_access!

  def install
    # Fix compilation with Xcode 9
    # https://github.com/sebastianbiallas/ht/pull/18
    inreplace "htapp.cc", "(abs(a - b) > 1)", "(abs((int)a - (int)b))"

    chmod 0755, "./install-sh"
    system "./configure", "--disable-silent-rules",
                          "--disable-x11-textmode",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "ht #{version}", shell_output("#{bin}/ht -v")
  end
end
