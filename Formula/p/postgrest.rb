class Postgrest < Formula
  desc "Serves a fully RESTful API from any existing PostgreSQL database"
  homepage "https://github.com/PostgREST/postgrest"
  url "https://github.com/PostgREST/postgrest/archive/refs/tags/v16.8.tar.gz"
  sha256 "892403ed2f61cfa4bf457fcd0ad8ec399f5b89cdf18109ad6f9b092a2416053d"
  license "MIT"
  head "https://github.com/PostgREST/postgrest.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3c21944009d537a6fcdced3229910c26647b0a132a583dff27c1c51754aa509e"
    sha256 cellar: :any, arm64_golden_gate: "c90dcd168cd59e47b425dbb48c2ca350b92df3c685b59fb75a6aa9656ec6680c"
    sha256 cellar: :any, arm64_tahoe:       "fdce1cacf48980047677510b63066d25343dc290f9b258a682c2461a1c20f652"
    sha256 cellar: :any, arm64_sequoia:     "78b40d52b15ee140d7e104c2babd65ff48e62906d46b667a1688ea973d97e034"
    sha256 cellar: :any, arm64_linux:       "4a1bbb062ebbba3eb949744236c9e85c3b09eee7da4e2f0e8d94886c1cef4dc3"
    sha256 cellar: :any, x86_64_linux:      "23eef7a09d490622af19215db936bb43e0055671c018f55b5095d4c6b2406975"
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
