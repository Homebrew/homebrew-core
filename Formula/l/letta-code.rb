class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.82.tgz"
  sha256 "5b6eb584fc08e3f22b5b2364f9001797ea6f3793498b59b33e5e06b4a111d774"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9a9fe8fb37f0aaa80c70ee4b03ba04bdb79abc12d4c07ee7489cfb7e86c5cef2"
    sha256               arm64_golden_gate: "6a3ad46d6c2cb5d3b5a5d7ab2bb9d287d5f0ec53c6cc64c7d6e345c33f9f8692"
    sha256               arm64_tahoe:       "6855d32515fe205a60c6b6eb2bbcd66178f3d1d56a77b0eb1db9120f22830abb"
    sha256               arm64_sequoia:     "51b27a56023ab6399b7c5dc736e8d8d669cf0f07fe7c84e5ee5e842e412d9c71"
    sha256 cellar: :any, arm64_linux:       "904c5ceb47d36f7b03f1f5fbaa9d0785506cbfdf36209bbef7edc8b9d343463f"
    sha256 cellar: :any, x86_64_linux:      "80980c5aa5c2233049b0cbade46f86058ef83266fc2fd2c87594a7ffe6c1799e"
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
