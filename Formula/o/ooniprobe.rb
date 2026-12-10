class Ooniprobe < Formula
  desc "Network interference detection tool"
  homepage "https://ooni.org/"
  url "https://github.com/ooni/probe-cli/archive/refs/tags/v3.31.1.tar.gz"
  sha256 "3bea44234f620073ba2510001c06e5345e5f27ecea03e6750adbac00e9d82c88"
  license "GPL-3.0-or-later"
  head "https://github.com/ooni/probe-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "73541fb9223a3e23d7c112466f10d23bbcc36deab0bdb188e528fc83a1e2c9f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79e5e83108fc864c3638101e612699a330f59186f4f9fe069e3bf536290e22d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b5876271b5595f5f9ce0cc3b5ae22d6edbb3e17ed86054800e667d5c4162a8f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2115307fd71ca74634ee3137628907476ebb237243a29618f1ba18b60483c3e"
    sha256 cellar: :any,                 arm64_linux:       "68b4d9a536d1c4abf6d01c8d17ecfc4b7280eb63021d73936500868b89426757"
    sha256 cellar: :any,                 x86_64_linux:      "7c9098451d3537499d5d6ad1c00d8b5752168e6e4304d4e270fb0385b7f576c0"
  end

  depends_on "cmake" => :build # for boring-sys2
  depends_on "go" => :build
  depends_on "rust" => :build
  depends_on "tor"

  uses_from_macos "llvm" => :build

  resource "ooniprobe-rs" do
    url "https://github.com/ooni/ooniprobe-rs/archive/refs/tags/v0.1.8.tar.gz"
    sha256 "9fe305e6f0deddd4d8a2a859a1806829315e8dc448885a7a184a4bc1c6f8c3c0"

    livecheck do
      url "https://raw.githubusercontent.com/ooni/probe-cli/refs/tags/v#{LATEST_VERSION}/internal/cmd/buildtool/userauth.go"
      regex(/userauthVersion = "(\d+(?:\.\d+)+)"/i)
    end
  end

  deny_network_access!

  def fetch
    resource("ooniprobe-rs").stage("ooniprobe-rs")
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "ooniprobe-rs/Cargo.toml"
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s if OS.mac?

    # See https://github.com/ooni/probe-cli/blob/master/internal/cmd/buildtool/userauth.go
    cd "ooniprobe-rs" do
      os = OS.mac? ? "macos" : OS.kernel_name.downcase
      arch = Hardware::CPU.arm64? ? "aarch64" : Hardware::CPU.arch.to_s
      cargo_args = std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
      system "cargo", "build", "--lib", "--package", "ooniprobe-ffi", "--release", *cargo_args
      (buildpath/"internal/userauth/lib"/os/arch).install "target/release/libuniffi_ooniprobe.a"
      system "make", "ffi-header", "STATICLIB_DIR=#{buildpath}/internal/userauth/lib"
    end

    system "go", "build", *std_go_args, "./cmd/ooniprobe"
    (var/"ooniprobe").mkpath
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ooniprobe version")

    # failed to sufficiently increase receive buffer size (was: 208 kiB, wanted: 2048 kiB, got: 416 kiB).
    return if OS.linux?

    (testpath/"config.json").write <<~JSON
      {
        "_version": 3,
        "_informed_consent": false,
        "_is_beta": false,
        "auto_update": false,
        "sharing": {
          "include_ip": false,
          "include_asn": true,
          "upload_results": false
        },
        "nettests": {
          "websites_url_limit": 1,
          "websites_enabled_category_codes": []
        },
        "advanced": {
          "send_crash_reports": false,
          "collect_usage_stats": false
        }
      }
    JSON

    mkdir_p "#{testpath}/ooni_home"
    ENV["OONI_HOME"] = "#{testpath}/ooni_home"
    Open3.popen3(bin/"ooniprobe", "--config", testpath/"config.json", "run", "websites", "--batch") do |_, _, stderr|
      stderr.to_a.each do |line|
        j_line = JSON.parse(line)
        assert_equal j_line["level"], "info"
      end
    end
  end
end
