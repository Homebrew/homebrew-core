class Dartaotruntime < Formula
  desc "Command-line tool for running AOT-compiled snapshots of Dart code"
  homepage "https://dart.dev/tools/dartaotruntime"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.3",
      revision: "a1c36d80a694895d4174b7229251261d7d524d2d"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    formula "dart-sdk"
  end

  bottle do
    manifest_sha256 "5195441d3cea7086c347e738a2444987ac7e8de426cb5de3cf153d2ca2c75641"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c5d39900e9d8d1edb50083bf65016f49fbb9472b398ba46b366a381b217d5e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43d7c345e0ab734cfad4a6d957f2bc136bb5733d3517e345a0c4f8db69a989b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10681cf997c8bfd619855b92ff58bfc8768ab745a5d6dbda5c21305ca9631028"
    sha256 cellar: :any,                 arm64_linux:       "66fc62b947ca71a2481be007c519adcba570214e601b5c8dd64a12adc9f11de7"
    sha256 cellar: :any,                 x86_64_linux:      "c791dd2ee6c4d8b51a5dc7cc63d632df5a72be53e74a9747aafc6408956510bc"
  end

  depends_on "ninja" => :build
  depends_on "dart-sdk" => :test

  uses_from_macos "python" => :build
  uses_from_macos "xz" => :build

  on_macos do
    depends_on xcode: :build # for xcodebuild
  end

  # always pull the latest commit from https://chromium.googlesource.com/chromium/tools/depot_tools.git/+/refs/heads/main
  resource "depot-tools" do
    url "https://chromium.googlesource.com/chromium/tools/depot_tools.git",
        revision: "ef300f0110c296bf8fe1ca5875f8880c8a69bad1"
    version "ef300f0110c296bf8fe1ca5875f8880c8a69bad1"

    livecheck do
      url "https://chromium.googlesource.com/chromium/tools/depot_tools.git/+/refs/heads/main?format=JSON"
      regex(/"commit":\s*"(\h+)"/i)
    end
  end

  allow_network_access! :test

  def fetch
    (buildpath/"sdk-src").install buildpath.children
    (buildpath/"depot-tools").install resource("depot-tools")
    mv "sdk-src", "sdk"

    ENV["DEPOT_TOOLS_UPDATE"] = "0"
    ENV.append_path "PATH", buildpath/"depot-tools"

    system "gclient", "config", "--name", "sdk", "file://#{buildpath}/sdk"
    system "gclient", "sync", "--no-history"
  end

  def install
    cd "sdk" do
      arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
      out = OS.mac? ? "xcodebuild" : "out"
      system "./tools/build.py", "--mode=release", "--arch=#{arch}", "copy_dart_aotruntime"
      bin.install "#{out}/Release#{arch.upcase}/dart-sdk/bin/dartaotruntime"
      prefix.install_metafiles Pathname.pwd
    end
  end

  test do
    dart = formula_opt_bin("dart-sdk")/"dart"
    system dart, "create", "dart-test"
    cd "dart-test" do
      system dart, "compile", "aot-snapshot", "bin/dart_test.dart"
      assert_match "Hello world: 42!", shell_output("#{bin}/dartaotruntime bin/dart_test.aot")
    end
  end
end
