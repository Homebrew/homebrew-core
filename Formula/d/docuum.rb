class Docuum < Formula
  desc "Perform least recently used (LRU) eviction of Docker images"
  homepage "https://github.com/stepchowfun/docuum"
  url "https://github.com/stepchowfun/docuum/archive/refs/tags/v0.27.4.tar.gz"
  sha256 "3d91d8cc0947a802ba22b0196cf48f857a010daf7b434c376a81e2acb47db187"
  license "MIT"

  bottle do
    manifest_sha256 "46c1c9fb28186111eb264815f5ca1817112edd946fa617709a5cc998c994dd6b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d5b9b207d95ae4bcc0b56f21b412a397f943d89ed3ce3134ca344b3ca5a7906"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a870043eeb6d51232d19f62dbed79f6d99d43b067f6a001475cd912029061f5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba3e6a153bd81bb0ac15041d119247eaa7b2a85670a85cc632374f58427ba799"
    sha256 cellar: :any,                 arm64_linux:       "9f2978a407ad51029e7efdce9cfcc3c980391e895872610eab65ab14753373dc"
    sha256 cellar: :any,                 x86_64_linux:      "af6f32a60e0661feff9cc0c0f47a816c32fd49295a5be938690c1321b824e1bd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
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
