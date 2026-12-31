class Sdns < Formula
  desc "Privacy important, fast, recursive dns resolver server with dnssec support"
  homepage "https://sdns.dev/"
  url "https://github.com/semihalev/sdns/archive/refs/tags/v1.9.4.tar.gz"
  sha256 "93a5a75cdf8907558110c1c148900e6bb4f512370348d94aa5918e884eb01e2c"
  license "MIT"
  head "https://github.com/semihalev/sdns.git", branch: "main"

  bottle do
    manifest_sha256 "cc68e47002310e6a4a7a5ff1490334f027a52c3bc72571e6ba8ab01c56f35171"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3c955a1c7d64f9cdc8a9ac7854dedc25790b550840c76d0cd087b19b5589b60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8087b025ada1a3e9b16636d783c60af533d9e058d98da17460167eec2e59596"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50a39ca63e1a07c55250a9414a5080a31dae550fc9b8a9b94402a9e95daf2b36"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "89283b6a0f0a7f1d5f774839f30222826352771a8a8b78c1fd229a50b63296d7"
    sha256 cellar: :any,                 x86_64_linux:      "7b7e40612cc51cb2d6c08403791cd6a18fab720367cf0ff846fa1b8b2b876cb1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build"
    bin.install "sdns"
  end

  service do
    run [opt_bin/"sdns", "--config", etc/"sdns.conf"]
    keep_alive true
    require_root true
    error_log_path var/"log/sdns.log"
    log_path var/"log/sdns.log"
    working_dir opt_prefix
  end

  test do
    require "open3"
    stdout, = Open3.capture3(bin/"sdns", "--config", testpath/"sdns.conf", "--test")
    assert_match "Default config file generated", stdout
    assert_path_exists testpath/"sdns.conf"
  end
end
