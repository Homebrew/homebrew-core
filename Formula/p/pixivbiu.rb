class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://github.com/txperl/PixivBiu"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "7269eb3a3eaa16ca2f5e9701b2ba4c2fdefcf05821c4aa5add3716f4d1068f38"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a1de6debdde3552af3aa3de166ba8a49c2e6dd5207d76e00b94c20301becf3e5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0eb1fde4663e5b5fe33036ec67e05d4cd155fdb0f02c4c8e4fa9dddd99f0241"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4fd19ccc008ba5ff5b6d8ed58da0fe3072402d3c73712ce716819b2ff870970d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "20cfb391f3c79d913688c08a95390345f904b2937ef1011a832998aff0c6c8ab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "feb67e2a15f5e8d845dbfb43d904ac3eb7fb9ca16d9179b90e2f18650f30bc33"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "720799f9f5245fb2b131265a9afec7fb353306a73f82ce10af2eb05d2f9e27ff"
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

    pid = spawn bin/"pixivbiu", "open=false"
    assert_match '"status":"ok"', shell_output("curl -fsS --retry 10 --retry-connrefused --retry-delay 1 'http://127.0.0.1:#{port}/api/v1/health'")
  ensure
    Process.kill "SIGINT", pid
    Process.wait pid
  end
end
