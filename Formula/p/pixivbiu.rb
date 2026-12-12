class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://github.com/txperl/PixivBiu"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.2.2.tar.gz"
  sha256 "dc793b33ade7068f22bdbbaca6bf9d31aa5ea977f3309c69469fc69ca664e371"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "54d0bba9abc8b0ec697f3f05b15628bf0c40f47b77025f5b52e78fa935ec0c58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93e7245e16ed90ca5f9c4713f59b8e683b63b08aa10b8f93ca3614b4a1e3a0be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8254304c37a10097f95bd4f34322dd655fa5391f0be9434aeef342726d1da23"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78460c2524e117cde2c13d79a47efa45f1f586713089150761d5382a752969ca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "51f5e6ca6b5dbffaef305a5f19958d409b367d43f214c92d57059136c2e2591d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "aff277c451b47c86afa0b72a6e531a701b173716a9f29a02cde17d9d82b41acf"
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
