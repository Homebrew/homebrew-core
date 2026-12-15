class Dartaotruntime < Formula
  desc "Command-line tool for running AOT-compiled snapshots of Dart code"
  homepage "https://dart.dev/tools/dartaotruntime"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.4",
      revision: "d3a238dfe09ec01d7a421364e6bca21e8d677ad3"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    formula "dart-sdk"
  end

  bottle do
    manifest_sha256 "867ef4add8761b1d3eb0e99fedd0142b0607b8b5564c99b2da482f6e658417a3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e44ea35bfcd7c321de9542e4bb5d07166e858a17d4e1360df180991c0b0d8e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72b1f4ddbd74e1960baf0aec2b560e781d457b4d6ad00f6892b40f84f64a329b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ab70353309368fe0ccfc83a3f720eb80123d25b523e97abe24b4ef73d222018"
    sha256 cellar: :any,                 arm64_linux:       "6b259b402bf51a37eb76bca8652003e8b601c1c1abdd35f04e82dd6277b71af0"
    sha256 cellar: :any,                 x86_64_linux:      "17723b9cb8939efca4b038b8f458a42f1c4747210ac10a6f001849e8af545004"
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
        revision: "85d0a225084de9575bd1ae560bd94f313c6dc4db"
    version "85d0a225084de9575bd1ae560bd94f313c6dc4db"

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
