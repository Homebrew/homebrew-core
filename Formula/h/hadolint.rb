class Hadolint < Formula
  desc "Smarter Dockerfile linter to validate best practices"
  homepage "https://github.com/hadolint/hadolint"
  url "https://hackage.haskell.org/package/hadolint-2.17.0/hadolint-2.17.0.tar.gz"
  sha256 "23e340e26453b48ab086946ff917a8243ccb9a5e78e2b8483534a00a36317601"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "96c5fed60ccf4618cae4ae91f711c5f6e0a070475dc8d95cd001ffb3b99d6117"
    sha256 cellar: :any, arm64_golden_gate: "944c293a6ee2e1d2b391c861639821a67258fc79c0cc5835c34f42d3c54c4378"
    sha256 cellar: :any, arm64_tahoe:       "910a3245ad8ecf462b6ac7d0cd481b5950574e7925b07568c7d6c16ca12e8608"
    sha256 cellar: :any, arm64_sequoia:     "345a3f1aabeb48a8e26840b6ba5682e0a02d2d68dd79e44b846417ce2943d681"
    sha256 cellar: :any, arm64_linux:       "eb08eea7612436c09ba504319ca69932bdfa6ac47d94858ff0a449ee53cb5974"
    sha256 cellar: :any, x86_64_linux:      "a4e4c24c8cf41a5584c0c5d58fd8a4ee81eb66d73f206cc23783ff8fda824c66"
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
