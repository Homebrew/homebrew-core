class GoCamo < Formula
  desc "Secure image proxy server"
  homepage "https://github.com/cactus/go-camo"
  url "https://github.com/cactus/go-camo/archive/refs/tags/v3.3.tar.gz"
  sha256 "e9559b80328487b01c6f18dd6c0317ffd2f3f812fff3c72d67a7d58776a23d1e"
  license "MIT"
  head "https://github.com/cactus/go-camo.git", branch: "master"

  bottle do
    manifest_sha256 "31375d1b5a6ee97ed2db44cdba356c630d935e8132ac2a2007950cad2d14b8e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bcacd748ffd7f2782d034c742c7aecf17bbd97979c2bee1f20cf04ea08a3e2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f76f4ee6a3b3606777b856f0bc6985c9e942793fc35ea395cd82e6f97e31cfe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28240d1f4584528b559d0c61db7efdf2ab54ebcd9fc28a4ed2836ad4ee068a5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "98271a9cef2c82d1f005133edc69706d5274e4096390fdc2a28b5e2d6a9386cb"
    sha256 cellar: :any,                 x86_64_linux:      "4b433e1e0168a3da3889c49f26d2e76d1de9b3053a42266adb4ec04fb15472d7"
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
