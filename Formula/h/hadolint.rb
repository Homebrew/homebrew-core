class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.20.0/hadolint-2.20.0.tar.gz"
  sha256 "1e1fba01bc7825a167ad57f9fea7701811f5a532c1e47d693d9e70d1aa8984bd"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "2686265e3ff5e6ce8a0acd52f9a7509d28034ef92dc8a0b560ef520f329b5c4c"
    sha256 cellar: :any, arm64_golden_gate: "b414f9574f655797d503b0998a35daa82b48f9ad928a0dd2e0ed8cffcf4cbf63"
    sha256 cellar: :any, arm64_tahoe:       "2a7039847bf7ca40f1c98f66475df3b3d27bc20284b2ee24de60906586af6b65"
    sha256 cellar: :any, arm64_sequoia:     "85609aea6a9cf6c3a37ceb91ccad5d3be4eb06b05d5a1f8c13164a0f1b78f732"
    sha256 cellar: :any, arm64_linux:       "80918e6ae4780fe558e82c8d89f85f76aebaa90f885cc1e173bd29bb0941d11f"
    sha256 cellar: :any, x86_64_linux:      "fee7d30346a725f7b6353b10d441f1b0ff578e112fe3d44a09b57c587b00eab2"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Workaround for GHC 9.14 until hadolint allows parallel >= 3.3
    system "cabal", "v2-configure", "--allow-newer=base,time"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    df = testpath/"Dockerfile"
    df.write <<~DOCKERFILE
      FROM debian
    DOCKERFILE
    assert_match "DL3006", shell_output("#{bin}/hadolint #{df}", 1)
  end
end
