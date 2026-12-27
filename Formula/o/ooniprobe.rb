class Ooniprobe < Formula
  desc "Network interference detection tool"
  homepage "https://ooni.org/"
  url "https://github.com/ooni/probe-cli/archive/refs/tags/v3.32.0.tar.gz"
  sha256 "cd32c17fdf543f627c7eae8b9475d1606bb18b83850206e7ee9261e11a1ad23c"
  license "GPL-3.0-or-later"
  head "https://github.com/ooni/probe-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7b6d310478bb0fd17357ebb446e53175a1dd453a62e7c4cef0349b9fbfcca355"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9847fb3e0e0850cc5b3194a9d7859fe08bbbae7a8f7e2df9058136a347def30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c5345018a8a128d02dc8c8f9cc3ecd8837693fd60457df4e639e64dac0eb875"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bcfeeba4c7dc0079b048bdfcc4443d99efc7fe09e7973292accfbb4bd132f372"
    sha256 cellar: :any,                 arm64_linux:       "93f331856f3cc124950a47e04e2fbd4b327f3d4d62113eb13c38aba9d04f7546"
    sha256 cellar: :any,                 x86_64_linux:      "564c8b0b1fabbb0199a8093be18a9bc1a26253f28b028a101a22315820e40bc5"
  end

  depends_on "cmake" => :build # for boring-sys2
  depends_on "go" => :build
  depends_on "rust" => :build
  depends_on "tor"

  uses_from_macos "llvm" => :build

  resource "ooniprobe-rs" do
    url "https://github.com/ooni/ooniprobe-rs/archive/refs/tags/v0.1.9.tar.gz"
    sha256 "fa71b05eaa729fd7b995362c23691986d700145e09b96ff72975b9e0847f1575"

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
      system "cargo", "build", "--lib", "--package", "ooniprobe-passport", "--release", *cargo_args
      (buildpath/"internal/userauth/lib"/os/arch).install "target/release/libpassport.a"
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
