class LettaCode < Formula
  desc "Memory-first coding agent"
  homepage "https://docs.letta.com/letta-code"
  url "https://registry.npmjs.org/@letta-ai/letta-code/-/letta-code-0.34.123.tgz"
  sha256 "dd8a53176b3fede5cd3099d95780799eab6c3b38f2a44cddb675f6b77a31b875"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "466213d8369c33f06b5d654a66572a22ea1fdcc63d61dea0f99a0054e2c26a02"
    sha256               arm64_golden_gate: "55c79acaa90cdf9158dbabb64f7a03c191900407dce0e9e88fb10e08b221c6cd"
    sha256               arm64_tahoe:       "de292047332d953e996efc3c1ac9f09db1ce8c7f8fe14e70ea8e5b8f6c2812c6"
    sha256               arm64_sequoia:     "42894c93998cfde0a829777e99eaac7af96d0c0741cf2b13fd66426d0ccf2c32"
    sha256 cellar: :any, arm64_linux:       "8d55a549d9b6cbc619e85e5cf0c080d67e9adb19188cd162e8442c53a3518145"
    sha256 cellar: :any, x86_64_linux:      "75a6ee65c9a5a56eba367493791958629878b4e01ffae44a4b67c9cb25ef2c55"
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
