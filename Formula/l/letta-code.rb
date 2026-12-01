class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.76.tgz"
  sha256 "b85a808f153fcf284fa2ca8c14357e2e360a7c8fc13c6c4f9a96fb9a2da306b4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "62ea39752eb94dfbc934ca1f2b0b6f899d144fadc88eb07b9f2e9dfb714acc54"
    sha256               arm64_golden_gate: "cdd754a8b3c44283a5efb4826e1fefb04a181b6efecc9ac44a07d39f67abaab1"
    sha256               arm64_tahoe:       "d1cdb367cb46c1bb9b5a4b6fb60602dc4164d36754c2194a5b4ca650ed47cf2e"
    sha256               arm64_sequoia:     "31f109936d33461bb460e9c24bcd8caa83eb569b9fbe67ff7565bf668e7481cc"
    sha256 cellar: :any, arm64_linux:       "cda58e9db36ba5127ddff1b49d144f1faf4865246086b01dcb3691479dd22cb5"
    sha256 cellar: :any, x86_64_linux:      "30da855116ab27f339029e141b19ec1f16f0b7e9664d0b78f738fc1832c7dd2d"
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
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.1.0.tgz"
    sha256 "15663ca4944844139023390f057e86f1897d855959ea7e96f151d4873be8c71f"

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
