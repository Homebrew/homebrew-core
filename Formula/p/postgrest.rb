class Postgrest < Formula
  desc "Serves a fully RESTful API from any existing PostgreSQL database"
  homepage "https://github.com/PostgREST/postgrest"
  url "https://github.com/PostgREST/postgrest/archive/refs/tags/v16.7.tar.gz"
  sha256 "592fa299711b0024de3201964b6965ed71db11ecad6e138b9ce741f15d90c188"
  license "MIT"
  head "https://github.com/PostgREST/postgrest.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e059c36a38f1c110965109df0005eff8309fdbd29230a306f46643b1ae2ae57e"
    sha256 cellar: :any, arm64_golden_gate: "d9d4a5be017dc44fe7d34a3cea421a6650f9e34a9139d7f2a5317634e678914a"
    sha256 cellar: :any, arm64_tahoe:       "c33d7a29bcdc9c3cf908c7bc7d6b6e86e3eaf8f20a54abc46fc71633ff818ce9"
    sha256 cellar: :any, arm64_sequoia:     "d147e7c682764c27a9b676de693aaf3d4066103e5066ae8433ec545a063b00d7"
    sha256 cellar: :any, arm64_linux:       "bc970ede173b15abb44b4f8cc6fdf559d8d5b6fbf3c4de01ee2e202648199cc9"
    sha256 cellar: :any, x86_64_linux:      "55312811144b46913d6b4f2a424bce38f32af8f7936faaa30409a3780a1d3cc8"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc@9.12" => :build
  depends_on "gmp"
  depends_on "libpq"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    # Workaround to build with GHC >= 9.10
    args = ["--allow-newer=base,fuzzyset:text"]
    # Workaround for https://github.com/fimad/prometheus-haskell/issues/82
    args << "--constraint=data-sketches<0.4"
    # Workaround for newer crypton not working with memory
    args << "--constraint=crypton<1.1"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--ignore-project", *args, *std_cabal_v2_args
  end

  test do
    output = shell_output("#{bin}/postgrest --dump-config 2>&1")
    assert_match "db-anon-role", output
    assert_match "Failed to query database settings for the config parameters", output

    assert_match version.to_s, shell_output("#{bin}/postgrest --version")
  end
end
