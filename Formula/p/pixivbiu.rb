class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://biu.tls.moe/"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "39b94d02fb434c8bd8372faa70cad0cf166ddea54f538734b6bca01e5e6dd44f"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ebfec96995a1bf04fbd8cdd2d51c771530aab19d652e089c971bdee752702ad4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9130855c2181428d39e898140d6c9e1ce19b5f5acb770afee7a0e3cf414201bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2be20502b80005f9f903998721c2f39fcf5d6b38c5262f6eeec69249fca76dc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c63503670554fbe0444b943bc2bac4719f4a7c0bada3152c923f7586563cb4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a3603e9c8df57b24ad030d6c59de1f2babdd2034cb5056e775b56134c08d82f0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "00a441f45983ce7ac6dbdeb1ed01728ed3c4a63eb59055b0125ef98e3a12a881"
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
