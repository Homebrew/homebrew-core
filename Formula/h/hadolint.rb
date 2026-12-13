class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.16.1/hadolint-2.16.1.tar.gz"
  sha256 "a42f0887d8a739fd9ac9cb78955a05f90eb6552dd5593adaed4dde1d41a8e2af"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "2a76217308ff662adbfaf3572a0950d09795402af6833f1f3865b2286d985f31"
    sha256 cellar: :any, arm64_golden_gate: "9abc5b19ad47c068d4227e801568715f9766ae0535b39556f333e4af461739b5"
    sha256 cellar: :any, arm64_tahoe:       "87865668240290ad78ea28f1b0be3aae3c13c8d3d7c66f49802780b7024f09dd"
    sha256 cellar: :any, arm64_sequoia:     "d6fd385a1e72bb501d4f53acc84aec56110d78780332e8aa991e7869e61392c1"
    sha256 cellar: :any, arm64_linux:       "c9ce142dd1d6cfe60754f4ee4e5cb20eca690b535c7ed5d2bad6d338cb9978cf"
    sha256 cellar: :any, x86_64_linux:      "30171078895a4c4fc19a16c5652a96cac5404efd5cd390bf4f23f0707abc40ce"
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
