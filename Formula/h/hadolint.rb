class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.18.0/hadolint-2.18.0.tar.gz"
  sha256 "a2af02a2233897ff637048a2ce95e34b22acd48951c6ed0aed3acf5ea3de544d"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "b31d34f829073514af4240086d6f521fdbf570f8b05058136965e685fdf4c599"
    sha256 cellar: :any, arm64_golden_gate: "140a0cb19aafd1811a6ffa1a3b0c8e7b18534b9db469e5fa54543bd3a5017efe"
    sha256 cellar: :any, arm64_tahoe:       "37fe50895af3b6dea9d68a82828319eed466981a9cb53b62f2b23ec472624534"
    sha256 cellar: :any, arm64_sequoia:     "c24af198a064c17f5f74217302577a49a8c8ba8fdd96c7f383c77c25354e9561"
    sha256 cellar: :any, arm64_linux:       "be6563b7c8121d9a1467e225fa20b7b69e453105e459275a502bf406843c23c3"
    sha256 cellar: :any, x86_64_linux:      "1d0053f4bf9a9fa93b135ff7d0d80113a597a9766c20a2b5f8b9c55c7329da52"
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
