class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://github.com/txperl/PixivBiu"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.2.3.tar.gz"
  sha256 "ec7613bb6ccff66645947fe42b52fc02d196dfcdfa497a0151980124354ef495"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d535d5458454daf7e568d28e45091ec8f210d58c228cff621597194741b55e28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0fc49c962e4d20d0aade71ced0f4a891fc1a6a29e1f8bb1dc71c34f0a1799667"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fecabff6870264f8522d491a85919287f3c45abc330a44fa7d67a92f23a253c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a047f9b1531395c8c51eb16e42b7a98a2a7e2e0d1adc33dadd2ed362eaebee9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ed88c07c212a1ad7415b40648841c8fc36f554f8a7ca243ae6d8bc3c719c193a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "34ef3090baabb0ea19ae4e8f54cd0237fa48c97c590fa1f2ae0951f5f4adc1a3"
  end

  depends_on "bun" => :build
  depends_on "go" => :build

  # `test do` block queries the health API of a local pixivbiu server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    cd "frontend" do
      system "bun", "install", "--frozen-lockfile"
    end
  end

  def install
    system "make", "dist", "VERSION=#{version}"
    bin.install "bin/pixivbiu"
  end

  test do
    port = free_port
    data_dir = testpath/"data"
    data_dir.mkdir
    ENV["PIXIVBIU_DATA_DIR"] = data_dir
    ENV["PIXIVBIU_SERVER_PORT"] = port.to_s

    with_test_process(bin/"pixivbiu", "open=false", signal: "SIGINT") do
      assert_match '"status":"ok"', shell_output("curl -fsS --retry 10 --retry-connrefused --retry-delay 1 'http://127.0.0.1:#{port}/api/v1/health'")
    end
  end
end
