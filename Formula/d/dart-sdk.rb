class DartSdk < Formula
  desc "Dart Language SDK, including the VM, dart2js, core libraries, and more"
  homepage "https://dart.dev"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.5",
      revision: "5c0d316d3a95d591473122071ac829c1b04b2d23"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9421ffef293a7ed735de021fb6a5ab296f72b4977bb3685535199c5fc237d66c"
    sha256 cellar: :any, arm64_golden_gate: "ec80933d6b1a25654e740a05aeba14b66a265c63feccaf293a1b8b3add46e065"
    sha256 cellar: :any, arm64_tahoe:       "051172dc7b262928bfc510cc155842863f4be928deffb98ad5c0a6810185c961"
    sha256 cellar: :any, arm64_sequoia:     "39e73db91c0b9d86fb2b11f0c9366683356347db301f83f4ec3c1be1f87dc13f"
    sha256 cellar: :any, arm64_linux:       "ea85ccc0435707002adc4632d621182847255e9753b89ab0ffdc45657ecdf337"
    sha256 cellar: :any, x86_64_linux:      "91301876b50d06742333365fc8b3553b4e56675d3444dc3eefd43d14bf7991e9"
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
