class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.100.tgz"
  sha256 "2e97f8c99306614ef57f95fcb78c7541d703897a74a39a523feacc3395ded99d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7bf08be0b941970292344e1fbcdfa841e570c3c70431ba3903b4379f6d9953ab"
    sha256               arm64_golden_gate: "5b82cf47e724541d77a064f403ace665dfc0fb8689754402e1e56604f252f723"
    sha256               arm64_tahoe:       "5fd876dc94b24fa1aef4e4f26555bf0ddf10e4218fcff460813a572da529e8f4"
    sha256               arm64_sequoia:     "b3a2e8a406b7606d2fbdec0937b5fd3736258dcbb1fffdfb3030c5c78939c852"
    sha256 cellar: :any, arm64_linux:       "967c2d7412ef9927824a8a3b5814d77ccc6a32bfb271cba82bce6a3bc3790a91"
    sha256 cellar: :any, x86_64_linux:      "37813bfa8eacd7d23e2f1fc74a96b864a4037fa23af88401a0fa1fed3ccc24f6"
  end

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "node"
  depends_on "ripgrep"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  resource "node-gyp" do
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.2.0.tgz"
    sha256 "737c31b6a9f3ec5e422af22790e159d80ea5be91f2b199ed632c3dafc8b9885b"

    livecheck do
      url :url
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Include nested copies installed by letta-agent-sdk.
    # Remove ripgrep pre-built binaries
    node_modules = libexec/"lib/node_modules/@letta-ai/letta-code/node_modules"
    rm_r(node_modules.glob("**/@vscode/ripgrep-*").sort.reverse)
    rm_r(node_modules.glob("**/@vscode/ripgrep").sort.reverse)

    # Remove Electron-only sharp fork with x86_64-only pre-built binaries
    rm_r(node_modules.glob("**/@janhapke").sort.reverse)

    # Replace node-pty pre-built binaries
    node_modules.glob("**/node-pty").each do |pty|
      cd pty do
        rm_r(["prebuilds", "third_party"])
        system "npm", "run", "install"
      end
    end

    # Replace sharp pre-built binaries
    rm_r(node_modules.glob("**/@img/sharp-*").sort.reverse)
    resource("node-gyp").stage do
      system "npm", "install", *std_npm_args(prefix: buildpath/"node-gyp")
      ENV.append_path "NODE_PATH", buildpath/"node-gyp/lib/node_modules"
    end
    node_modules.glob("**/sharp").each do |sharp_dir|
      cd sharp_dir do
        ENV["SHARP_FORCE_GLOBAL_LIBVIPS"] = "1"
        system "npm", "run", "build"
        rm_r("src/build/Release/obj.target")

        # help letta.js find source-built sharp
        sharp = Pathname.pwd.glob("src/build/Release/sharp-*.node").first
        (sharp_dir.parent/"@img"/sharp.basename(".node")).install_symlink sharp => "sharp.node"
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/letta --version")

    output = shell_output("#{bin}/letta --info")
    assert_match "Pinned agents: (none)", output
  end
end
