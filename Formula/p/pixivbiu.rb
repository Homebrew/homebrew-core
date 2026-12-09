class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://github.com/txperl/PixivBiu"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.2.1.tar.gz"
  sha256 "1cfa15e33ac15e716d36bd1760d833ec484f5dafd61c9c507dcb3764226380c1"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e3d05ff67fb3b8acef2fce5470d436d05eafb5456f3720d85f5a536042d867e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28291a6468920d2ae96486dd7f19c980227fcee90e02fbc2002bb920f46935b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23f7fb7ad1a4542e6960ff682e41c21b18efd80901922638f7c07ac44e2c6c5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7fbab257eb47f015792d154119bfd7e85f3c2f50c758f8b80dbfadd76e04e72"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "64a5de43828c15dbed13fc1294d7b5fa4c8c78d1954118bf5c66c3b2b6dff3bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b42259e063da2545f6aa2392c2514696a065f623ed11a728b4b7a5676acb3db7"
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
