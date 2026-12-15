class DartSdk < Formula
  desc "Dart Language SDK, including the VM, dart2js, core libraries, and more"
  homepage "https://dart.dev"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.4",
      revision: "d3a238dfe09ec01d7a421364e6bca21e8d677ad3"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "476097b81fd037faa819ffca17158495cd91be04f0b31f963925ccbcf0bdef10"
    sha256 cellar: :any, arm64_golden_gate: "beeba9504a4aa2db2d1827e864dfe9a7b4f692d4c9383fd4323f2703ebbd66ff"
    sha256 cellar: :any, arm64_tahoe:       "bd3165cfec40d794f907539a93c1b9ddd8840253a40ce21e963634ede467027b"
    sha256 cellar: :any, arm64_sequoia:     "68c78a88fb2b72dfb864919d7b57fa3ee4dc9513893c6607edd8b331f8fb0a1a"
    sha256 cellar: :any, arm64_linux:       "fb95ec7a53b98532a11785b371249e44dcc8d209c1b019d615c639942809b3c0"
    sha256 cellar: :any, x86_64_linux:      "84255afd8184e2e01fd6dcf2413e2006088af31437c04e09e5d1e1c20e398202"
  end

  depends_on "ninja" => :build
  depends_on "rust" => :build

  uses_from_macos "curl" => :build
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
      # Avoid hanging when the bootstrap SDK's VM service cannot bind to localhost in the sandbox
      inreplace "utils/ddc/BUILD.gn", '"--no-source-maps",', '"--no-source-maps", "--omit-memory-summary",'
      arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
      out = OS.mac? ? "xcodebuild" : "out"
      system "./tools/build.py", "--mode=release", "--arch=#{arch}", "create_sdk"
      libexec.install Dir["#{out}/Release#{arch.upcase}/dart-sdk/*"]
    end
    bin.install_symlink libexec/"bin/dart"
  end

  test do
    system bin/"dart", "create", "dart-test"
    cd "dart-test" do
      assert_match "Hello world: 42!", shell_output("#{bin}/dart run")
    end
  end
end
