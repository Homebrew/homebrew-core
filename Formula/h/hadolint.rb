class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.20.0/hadolint-2.20.0.tar.gz"
  sha256 "1e1fba01bc7825a167ad57f9fea7701811f5a532c1e47d693d9e70d1aa8984bd"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "0763c5bf94c55d63ddfec063eae63ff6a1b5b249ff5d6d62fdb4139b3e59fd64"
    sha256 cellar: :any, arm64_golden_gate: "2c1e6912f2b5a3175b04c9da59e47cf7e94ced2fd45d6a3f682764dc9ac9036a"
    sha256 cellar: :any, arm64_tahoe:       "10034d51e4c3e557bed6ff8e19602b04807d840762616a00987897d71d936f77"
    sha256 cellar: :any, arm64_sequoia:     "f7ad7281065a2394d225f6bcef3221760f7daa6946a1959cfe1770fdf0db5a50"
    sha256 cellar: :any, arm64_linux:       "a7dcc4dde6be240c1001ab9eb4e4451a4d3f33daf60f6b62b3470582c9f3211f"
    sha256 cellar: :any, x86_64_linux:      "c8c6d03f65107b46ce85febb88fff737232f8e0f724b36825daa162440639e14"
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
