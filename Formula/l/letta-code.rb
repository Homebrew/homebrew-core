class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.129.tgz"
  sha256 "ff41ae1191841c75baa656a3d4f432adb4fd69cd402ac3dcfe0fb4b9f160c6a1"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "518b11fc1e8db4b0d952023bf0998520e682547d626782e26f40e28cb9c7f3de"
    sha256               arm64_golden_gate: "e8f611e04f661b23f9db2adc257ab54a59b55c680807856d6c2f4e8e703b0b00"
    sha256               arm64_tahoe:       "6ac7a8d966300990d560104820cd3e17e5303a7185769baaef350fb12b3b74d2"
    sha256               arm64_sequoia:     "3ddd1a5d3bd0ca57fadfa43e85cf3dc59650eba4f8e09bca9611b56a2b5fc0c7"
    sha256 cellar: :any, arm64_linux:       "9a638a77cbd3d1cfaf977340e6ff33ea9f12fcc7fb960229e02140486202b5a2"
    sha256 cellar: :any, x86_64_linux:      "85c9d0698f6decd832e98b0dd5adad8a6c435994487d5f6e4619a3a6e4ca1e4c"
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
