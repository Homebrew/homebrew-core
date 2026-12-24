class AllSmi < Formula
  desc "GPU monitoring tool for NVIDIA/Jetson/Apple Silicon/Tenstorrent"
  homepage "https://github.com/lablup/all-smi"
  url "https://github.com/lablup/all-smi/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "f57fb2cfada9c0593cc8e1cca80295e0bd0e66abee580ae96f9716277cfd5c93"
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
    manifest_sha256 "82b91fb7e04503d31281c582bb0f4a7c265cb0076a011e737489cda9f05b5429"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae2dab9200fae09b0ece40a4150cc9e9361229d8c47c984291097f40140bf254"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc0f7baf9385d18358a6fc96b562e5b74dec4779d6390a50d99bf64b9a6f49a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8380340bc79da9d4f466cec7c027fa0c5d23f528f16d21c9b9d65dd05813be6"
    sha256 cellar: :any,                 arm64_linux:       "a39a6507669c13cfa0449bfb448b9aad3101f0b6c000a601785eefd78ebb3606"
    sha256 cellar: :any,                 x86_64_linux:      "a4d83a214b271da351e2cc0041903f5d3eafa6e1ba8130a1ba9f8fcb72b3805f"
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
