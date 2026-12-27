class AllSmi < Formula
  desc "GPU monitoring tool for NVIDIA/Jetson/Apple Silicon/Tenstorrent"
  homepage "https://github.com/lablup/all-smi"
  url "https://github.com/lablup/all-smi/archive/refs/tags/v0.31.3.tar.gz"
  sha256 "396cc46e5c0e755162f937db20d5b134816f3f3e33c6cde9ed62244f6fce202c"
  license "Apache-2.0"
  head "https://github.com/lablup/all-smi.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "57b56b2e86efc37ba540775ee6bf6315d4d84aed6ce05814924112ab40d111f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "294bc2c4697ed464bfc77175f7c69baba5dbc985c033d7b6d4605d4e6dfcbb5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa554e4d37471633a4e747e0a3b59b5d3d1f4eb122c528c6cad727dfb42fcd00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c984f1c05ebd3875863064d97f008dbfe5d9c15c5a4c6d62c8ebd5fff59fae3c"
    sha256 cellar: :any,                 arm64_linux:       "1c5dc167191ddcaabb80c97d4bcc0cea9a179222c07477faa3016b7aa8a410d6"
    sha256 cellar: :any,                 x86_64_linux:      "b740de71f845068ff0d5655808180681f3fa7cc1830c13ca34f73778c38e8a41"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "protobuf" => :build
    depends_on "libdrm"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--target-dir", buildpath/"target", *std_cargo_args
    man1.install "docs/man/all-smi.1"

    return unless OS.linux?

    system "cargo", "build", "--release", "--locked", "--lib",
           "--target-dir", buildpath/"target", "--package", "all-smi-amd-plugin"
    (lib/"all-smi").install "target/release/liball_smi_amd.so"
  end

  service do
    run [opt_bin/"all-smi", "api"]
    keep_alive true
    log_path var/"log/all-smi.log"
    error_log_path var/"log/all-smi.log"
    process_type :background
  end

  test do
    assert_match "all-smi #{version}", shell_output("#{bin}/all-smi --version")

    system bin/"all-smi", "--config", testpath/"config.toml", "config", "init"
    assert_path_exists testpath/"config.toml"

    output = shell_output("#{bin}/all-smi --config #{testpath}/config.toml config print")
    assert_match "schema_version = 1", output
    assert_match "default_mode", output
  end
end
