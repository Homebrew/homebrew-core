class AllSmi < Formula
  desc "GPU monitoring tool for NVIDIA/Jetson/Apple Silicon/Tenstorrent"
  homepage "https://github.com/lablup/all-smi"
  url "https://github.com/lablup/all-smi/archive/refs/tags/v0.31.1.tar.gz"
  sha256 "d9149c774e9b3e6598d35dc3c6b2c3e231f651f710f1344bde00b6266fe4c42f"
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
    manifest_sha256 "acdc1610daaf6d0f5c28c73293cb741a567076f4b898ddb778aec2a537033afc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bddeeb2d99066971c7e2a14ea5278e348ba35893bdee778ddb4646fb0a6f38fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6a145f6b67689f55fd0e4085735acd80bae8586e0a2dbfad841825d0fdf8fc0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17c72929669e64f9c0632c5b0616847ae73cf52248fa3f660b8946835e1d7a4d"
    sha256 cellar: :any,                 arm64_linux:       "926fd524d2e429b9907b52ccd55b44c9e916d31fd061538df1afb987563d86db"
    sha256 cellar: :any,                 x86_64_linux:      "238da93546dc64c2a98e7a92c7024ee96138250aff8669109e3a4049afc1767c"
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
