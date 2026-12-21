class Docuum < Formula
  desc "Perform least recently used (LRU) eviction of Docker images"
  homepage "https://github.com/stepchowfun/docuum"
  url "https://github.com/stepchowfun/docuum/archive/refs/tags/v0.27.5.tar.gz"
  sha256 "4d63e74d5e1ca1c0c8a8b74d8e653368f7cc037007ce1299dd4a3242267aa479"
  license "MIT"

  bottle do
    manifest_sha256 "df8647b6eb591788d5416dc1d0bc3888e85d04f184e8e8a37b7492dc37954002"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6ec1a29d002107f4eef12dde710f2151456acc9e7041a76e8cf7a3c52cfb725"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74d800072ba1da7b048586971ebd3480fdd1c5c0d1e8323b2b668d1c1e870043"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ecb8830c5b3c45d7b32bf8f77ebf923f04bb741ce040bc2a6506dad580cad928"
    sha256 cellar: :any,                 arm64_linux:       "ac0114c6c0dd27d27ae9fe54a88839f22b4b028ad37cb925237994be68c4d0dc"
    sha256 cellar: :any,                 x86_64_linux:      "0b3940f79281bc75c3741861762641f8bd573af33aa15b6e69c72170a054b58e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "man/docuum.1"
  end

  # https://github.com/stepchowfun/docuum#configuring-your-operating-system-to-run-the-binary-as-a-daemon
  service do
    run opt_bin/"docuum"
    keep_alive true
    log_path var/"log/docuum.log"
    error_log_path var/"log/docuum.log"
    environment_variables PATH: "#{std_service_path_env}:/usr/local/bin"
  end

  test do
    started_successfully = false

    Open3.popen3({ "NO_COLOR" => "true" }, bin/"docuum") do |_, _, stderr, wait_thread|
      stderr.each_line do |line|
        if line.include?("Performing an initial vacuum on startup…")
          Process.kill("TERM", wait_thread.pid)
          started_successfully = true
        end
      end
    end

    assert(started_successfully, "Docuum did not start successfully.")
  end
end
