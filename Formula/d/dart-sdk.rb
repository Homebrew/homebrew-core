class DartSdk < Formula
  desc "Dart Language SDK, including the VM, dart2js, core libraries, and more"
  homepage "https://dart.dev"
  url "https://github.com/dart-lang/sdk.git",
      tag:      "3.14.2",
      revision: "00891b1a251ec6b56a9819c6e2fedad7a9de5372"
  license "BSD-3-Clause"
  compatibility_version 4

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "79119d4cb034a1f77bc2fedf0a43e6a07de5ebee1199fb0415f7d09f21929b08"
    sha256 cellar: :any, arm64_golden_gate: "708bee4aec873b79dbbea5b8f21f54698bbfcd9eb8bb4ed7197012983435aa0a"
    sha256 cellar: :any, arm64_tahoe:       "3c19bef86e3a9d50ad107d3024ec6dbf073eec5bdd10c101b2ed0891d6888724"
    sha256 cellar: :any, arm64_sequoia:     "67ce7f7ce3930dca00cd37cf657654f756eb9e60ca52a23b0808b9aaeb96297a"
    sha256 cellar: :any, arm64_linux:       "dc67ddb260779c4dc5c37b8a26232cab3e2601a4be0b529364100ea56e04d488"
    sha256 cellar: :any, x86_64_linux:      "46bdc5a9739ebdd083d48d5fc600261754f50b42c30a71cfb92187e13296eee9"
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
