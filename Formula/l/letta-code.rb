class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.124.tgz"
  sha256 "65da2e7a39ad35e26a4052a631ee9d2849efbad06b498ae41451adea059a81dd"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2835aa49f5110c3f2eb04138ea6a4c29be475e5a1868bfecf82f71e0f5fdeeb6"
    sha256               arm64_golden_gate: "cbf1a2a10dab6be4591d4d827ba507d7fef928473cdde7acec0ecd156f634b58"
    sha256               arm64_tahoe:       "0287bcf63ff7a51cbaf57c498a40bf16a8b6e0dbb283bb03fb1d28e8fd58f055"
    sha256               arm64_sequoia:     "efa1e264ef802ab648f636e4971af0b3f0a80c9ee71d594e4a9334216c713442"
    sha256 cellar: :any, arm64_linux:       "1c1edfddb2fddc8b46def46f5322fc214e48a165314fd8dd5e9f93b175d2a4da"
    sha256 cellar: :any, x86_64_linux:      "34db60c69e87bb7b408f8d3263e41af513de579c7211a71ea8c142f1973eac42"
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
