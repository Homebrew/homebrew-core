class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.140.tgz"
  sha256 "2f989c4342ad851ee90270d130ef58e381e4c69fb4447d484c70ddd984b3734a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8da63561db488ddfb83ed26da6be90547f124913a147817e14dfe88b6a04d7b8"
    sha256               arm64_golden_gate: "8bda7b38a3ce35ee4261e6c44c30e6d560548309b89a910780649f61ebb6b021"
    sha256               arm64_tahoe:       "11d3cae769940f04794ebd532e2860267349d7d2ec2691ae95add5abf7dee49e"
    sha256               arm64_sequoia:     "a6e7e3f49e8b16706d0386efe5aa9930c75cfea95339f77a15a2d2455441b1d0"
    sha256 cellar: :any, arm64_linux:       "fd75f4c9600bc58e303aaaaf0098be2481a8f0f58b16de74b68029490d5fa473"
    sha256 cellar: :any, x86_64_linux:      "12e4962ba1f6925826132e7c6fed088b3efc8313935b06c3d8c0e9d5f95de9ed"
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
