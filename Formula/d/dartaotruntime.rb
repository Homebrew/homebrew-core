class Dartaotruntime < Formula
  desc "Command-line tool for running AOT-compiled snapshots of Dart code"
  homepage "https://dart.dev/tools/dartaotruntime"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.2",
      revision: "00891b1a251ec6b56a9819c6e2fedad7a9de5372"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    formula "dart-sdk"
  end

  bottle do
    manifest_sha256 "433bed14fa00dc42144f16dc9cb40db7f1b5b73a39dd7cd9063b06416147279a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c28cc0fe562eeb118f3541d9711e6e4f0f9e58c7361262937b3f3b24bea44f11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a72b24667fe35d3d50101d4ca7b26ed8f99111c2504e8df77a52e9982056f99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7d689b943c863d115d1d8a52deafb55dfd64ff48cfedecc5cb4457d504bb6a5"
    sha256 cellar: :any,                 arm64_linux:       "4382b877a690d0ba679c16b97183a59a5ab2b14a1ecb713460cdc5b4449141fd"
    sha256 cellar: :any,                 x86_64_linux:      "539c56dbe001e90a9f1f857b5c37405f54bb8cb4d4cf77ed5aca35c3c4754c00"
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
        revision: "82ce5edfbbb5fceb92ad43f5a5f1c91cd2cbb2a5"
    version "82ce5edfbbb5fceb92ad43f5a5f1c91cd2cbb2a5"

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
