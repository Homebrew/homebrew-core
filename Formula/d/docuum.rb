class Docuum < Formula
  desc "Perform least recently used (LRU) eviction of Docker images"
  homepage "https://github.com/stepchowfun/docuum"
  url "https://github.com/stepchowfun/docuum/archive/refs/tags/v0.27.5.tar.gz"
  sha256 "4d63e74d5e1ca1c0c8a8b74d8e653368f7cc037007ce1299dd4a3242267aa479"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "2673beff82be276f82010216b0bbb177d7825bd52239b84f049cd41ce746bbf8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30fbb232fcb0a051ee8fb0c97640fd64df220ba32f0bc367d39eb8fb8b94a9fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50115aff27fe7c06e33770e38dc1c05b18b0d491e38579bc7de3de92ef76a345"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e22b394e58933a2b5bc053b65bca23fb5d491239dca5f65f70bcf0bcb98b5b1e"
    sha256 cellar: :any,                 arm64_linux:       "7e784600c24866efe65705acc33e8319ff20a338e28cba2d93d6ee4b500f6daf"
    sha256 cellar: :any,                 x86_64_linux:      "3f8b23261bb869e84960394f53981a4f653a8351590f98af6beb4316a58b7b49"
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
