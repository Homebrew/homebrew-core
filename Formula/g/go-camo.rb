class GoCamo < Formula
  desc "Secure image proxy server"
  homepage "https://github.com/cactus/go-camo"
  url "https://github.com/cactus/go-camo/archive/refs/tags/v3.2.tar.gz"
  sha256 "098e7f945771ff6d8fd935217cc1b800b1df7cd1045e9508efec1bfe6da57ef3"
  license "MIT"
  head "https://github.com/cactus/go-camo.git", branch: "master"

  bottle do
    manifest_sha256 "0b5b4ebd5aa7ae1f29f0e5f65f593e0d78b05038b17a02f72c8d67b475d6ac3d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "47ab6258a657f92fa626cad49a358e81365afb0984323f8850409720d5b7bd92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44bafa6058061a1c99d7512d5ec74d39a218b1b59e627fdeae8ace6bc9892840"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83b0ab89595cf0c6dd7ff8d4a36af027c2deef8ceb0c7be7379cae993e6f708a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a274f9fe0a1d76edbcea65e9764e05612be7b996367640bc9ebb8c2721cee4c9"
    sha256 cellar: :any,                 x86_64_linux:      "b503e3f10b52f5a05a405bae7a8823c62750a93cf9a3b44fff83dacdac94e0ae"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.ServerVersion=#{version}"
    tags = "netgo,production"
    system "go", "build", *std_go_args(ldflags:, tags:), "./cmd/go-camo"
    system "go", "build", *std_go_args(ldflags:, tags:, output: bin/"url-tool"), "./cmd/url-tool"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/go-camo --version")
    assert_match version.to_s, shell_output("#{bin}/url-tool --version")

    port = free_port
    with_test_process(bin/"go-camo", "--key", "somekey", "--listen", "127.0.0.1:#{port}", "--metrics") do
      sleep 1
      assert_match "200 OK", shell_output("curl -sI http://localhost:#{port}/metrics")
    end

    url = "https://golang.org/doc/gopher/frontpage.png"
    encoded = shell_output("#{bin}/url-tool -k 'test' encode -p 'https://img.example.org' '#{url}'").chomp
    decoded = shell_output("#{bin}/url-tool -k 'test' decode '#{encoded}'").chomp
    assert_equal url, decoded
  end
end
