class GoCamo < Formula
  desc "Secure image proxy server"
  homepage "https://github.com/cactus/go-camo"
  url "https://github.com/cactus/go-camo/archive/refs/tags/v3.4.tar.gz"
  sha256 "cb910c815644e6e2ecaba86543d16b74135ade9a9c65721931acfc7b03992bba"
  license "MIT"
  head "https://github.com/cactus/go-camo.git", branch: "master"

  bottle do
    manifest_sha256 "50b52fea3f770ef858b502a8fef2393d6d20fbde10badc56d2a32ee7d2f91d68"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a129d0b459067f73f050b7299b1cbd096eed0e93874c7731e0fa26f516176500"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96a86e529c5e55db58656cd291d7ee9715b15f76825dda0e36a27ddce0a75775"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e801b5a8dd0fe4deda010e5d61b32022ac523dfbd6fba79aed746505336d33b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8cc231b9d4cc1a34e63bac5c4aef252b852bfc0dc3a48b863dbe4b9626528d10"
    sha256 cellar: :any,                 x86_64_linux:      "6fa0b1830aa6d442bb3cc158854bce271ff0fbe02c8f3297f9fe42b9669fe99e"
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
