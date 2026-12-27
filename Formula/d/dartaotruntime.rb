class Dartaotruntime < Formula
  desc "Command-line tool for running AOT-compiled snapshots of Dart code"
  homepage "https://dart.dev/tools/dartaotruntime"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.5",
      revision: "5c0d316d3a95d591473122071ac829c1b04b2d23"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    formula "dart-sdk"
  end

  bottle do
    manifest_sha256 "5de2eac92fe6a19252dab8c0720309ce185fb8c27bd5015a0a1d0229b0f92d8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8927bc3e1417cda30de0b1c840b99d341bf65d280b13178e2c4a3adc26195e16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "65f767dffec5e7f37c4093b9990a2c0bd5ae398bf924e9ff10cc17addcbf1246"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "36d371d93e1810289ce5991301814187ad5b26a05235cc3219bbbe3ba0876f52"
    sha256 cellar: :any,                 arm64_linux:       "04604f03bad4975f46b6b21e4d44aba8d9ba661cf8a90421e26c091cc6c7edb8"
    sha256 cellar: :any,                 x86_64_linux:      "4932ecf4619013516d619937be7d714c69ae29e5f829138d5446b38e1339dbb8"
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
        revision: "b2a311149f6f3cc58159b0efaff73fbcea20b6fd"
    version "b2a311149f6f3cc58159b0efaff73fbcea20b6fd"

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
