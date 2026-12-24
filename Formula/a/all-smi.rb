class AllSmi < Formula
  desc "GPU monitoring tool for NVIDIA/Jetson/Apple Silicon/Tenstorrent"
  homepage "https://github.com/lablup/all-smi"
  url "https://github.com/lablup/all-smi/archive/refs/tags/v0.31.2.tar.gz"
  sha256 "3f935a05f1b7d7a620ff7faa2647b18c5e75f83e854fc03923e8955c1a936819"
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
    manifest_sha256 "0b5e46c3d31150351bc9598e0d51fdc619f575201a380442dd9f14f3e9c9ef58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b1b2702be7dded2edcdd20b9084ae0e26d993e77be2f730a4f8f4072052cf5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "245757fced6a64a7adf2db709731cece9249040ae5c0837d384710c693fb94dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7dda3291d9ff175d886f53db851d30e0e840c28dbf5467ff7a0c027a649a1ad1"
    sha256 cellar: :any,                 arm64_linux:       "e5e71c3c9b7c9d8346f1f6303e2eef8096b7f5734f1e9b6301c01aaa8968a943"
    sha256 cellar: :any,                 x86_64_linux:      "26d7b5df1c987e0611e16ccbd81a8a4f03e23d17ed872f7bf958fc081a0fe3f8"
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
