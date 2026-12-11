class Noir < Formula
  desc "Attack surface detector that identifies endpoints by static analysis"
  homepage "https://owasp.org/www-project-noir/"
  url "https://github.com/owasp-noir/noir/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "50df85aeb8d191e8bd76b92478e89bc25e3247c285421634530fdb3a7f594337"
  license "MIT"
  head "https://github.com/owasp-noir/noir.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "05ca01f505c12f765339e39a9d45a0258abea0e3092c621e8ee5a401a726066e"
    sha256 cellar: :any, arm64_golden_gate: "ced06209a1b32eb42f65dc1ed6c2a2fa366311e998b88b85eacd0f57a22861e5"
    sha256 cellar: :any, arm64_tahoe:       "499e3d579c817e898b52e11cf3eff7c5e265ced3cd11cbc7ace6be8c7e4784b2"
    sha256 cellar: :any, arm64_sequoia:     "2f5c07f64d253cc9d5a366e1a385a1bddc4f322a30e79daa250b5d31331b2e26"
    sha256 cellar: :any, arm64_linux:       "b63b56b01e4185b9f68caf173e4a3a87f040c0153d9949d8948ab166fdd25ab8"
    sha256 cellar: :any, x86_64_linux:      "974bb3af0ad99cd510a328e1ae8087c8978429f03f69702380d58db22f6afacb"
  end

  depends_on "crystal" => :build
  depends_on "pkgconf" => :build
  depends_on "bdw-gc"
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pcre2"

  uses_from_macos "libxml2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "shards", "install", "--production", "--skip-postinstall"
  end

  def install
    system "shards", "build", *std_shards_args
    bin.install "bin/noir"

    generate_completions_from_executable(bin/"noir", "--generate-completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/noir --version")

    (testpath/"api.py").write <<~PYTHON
      from fastapi import FastAPI

      app = FastAPI()

      @app.get("/hello")
      def hello():
          return {"Hello": "World"}
    PYTHON

    output = shell_output("#{bin}/noir scan --no-color . 2>&1")
    assert_match "Generating Report.", output
    assert_match "GET /hello", output
  end
end
