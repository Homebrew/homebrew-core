class Shpool < Formula
  desc "Persistent shell session manager"
  homepage "https://github.com/shell-pool/shpool"
  url "https://github.com/shell-pool/shpool/archive/refs/tags/v0.11.8.tar.gz"
  sha256 "d73937c9ecd7c3e5f3d92317e686b90786ce615bb14582431438d27e6c2e5ef6"
  license "Apache-2.0"
  head "https://github.com/shell-pool/shpool.git", branch: "master"

  bottle do
    manifest_sha256 "fd5980abd2282e06f1b9c11a0174080fcd14eafb389eb4ea2ceeb327af52eb9f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6ccd439e144783d49e597adc6ec58d6529e1b80cf52dbefbceafe4291c9945a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb398d7c7da1df27e97868beae4e1924128232391360467c46e3eb1994e3381f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a1099868dc1ac298983fb2ba7b5b78335b23b97882c28e7734ae4c2651975e2"
    sha256 cellar: :any,                 arm64_linux:       "dbb114d4fcc7a0219eec87664a9271ee890506efec650283f4a02a8c8d1664c3"
    sha256 cellar: :any,                 x86_64_linux:      "2e89d3fbcad761646ab126c17f5a2b24cbd48a63c6c2ec83efb0d483bf3ae3c6"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "shpool")
  end

  service do
    run [opt_bin/"shpool", "daemon"]
    keep_alive true
    log_path var/"log/shpool.log"
    error_log_path var/"log/shpool.log"
  end

  test do
    socket = testpath/"shpool.socket"
    args = [bin/"shpool", "--socket", socket, "--config-file", File::NULL, "--no-daemonize"]
    with_test_process(*args, "daemon", out: File::NULL, err: File::NULL) do
      sleep 3
      assert_predicate socket, :socket?
      sessions = JSON.parse(Utils.safe_popen_read(*args, "list", "--json")).fetch("sessions")
      assert_empty sessions
    end
  end
end
