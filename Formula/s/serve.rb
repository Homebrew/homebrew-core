class Serve < Formula
  desc "Static http server anywhere you need one"
  homepage "https://github.com/syntaqx/serve"
  url "https://github.com/syntaqx/serve/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "8da2d79669d54cf8c19abda2ec6ab831255881d18ae672619f498cf20379c888"
  license "MIT"
  head "https://github.com/syntaqx/serve.git", branch: "main"

  bottle do
    manifest_sha256 "fb7ae05a6b14debc6fdf9cf558532b5d7ed1f00c6db9719cd77c25ff9a00a14d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8cfbe98655ce583c22330a7560c109e182dd22532a988eabe74f9351fcf83691"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8cfbe98655ce583c22330a7560c109e182dd22532a988eabe74f9351fcf83691"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cfbe98655ce583c22330a7560c109e182dd22532a988eabe74f9351fcf83691"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "71cf933f9e07470e989e8a9898d71eb0926ba0e202bae4df1fd86986b638ce5f"
    sha256 cellar: :any,                 x86_64_linux:      "e66820ab79078e0cb265c74ed1e5219bc9efa413d0e30e6d75014ec543e65597"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/serve"
  end

  test do
    (testpath/"index.html").write("<h1>serve</h1>")
    port = free_port
    with_test_process(bin/"serve", "-port", port.to_s, signal: "HUP") do
      sleep 1
      output = shell_output("curl -sI http://localhost:#{port}")
      assert_match(/200 OK/m, output)
    end
  end
end
