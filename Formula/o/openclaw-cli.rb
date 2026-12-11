class OpenclawCli < Formula
  desc "Your own personal AI assistant"
  homepage "https://openclaw.ai/"
  url "https://registry.npmjs.org/openclaw/-/openclaw-2026.12.7.tgz"
  sha256 "5fd2b33b080d8dcc62c8ea2ede3937becff02390e1e4eb8d2da33ae20d3c2cdc"
  license "MIT"

  bottle do
    manifest_sha256 "db2aa4372a88d799812e7a5cf1ad6e05aa6ca18829d1e2c513b3bf4a6341e40f"
    sha256               arm64_golden_gate: "94671a167ff6c81035ccb797e142c054e0d8361d69e03120531bb1af9b6fe051"
    sha256               arm64_tahoe:       "94671a167ff6c81035ccb797e142c054e0d8361d69e03120531bb1af9b6fe051"
    sha256               arm64_sequoia:     "94671a167ff6c81035ccb797e142c054e0d8361d69e03120531bb1af9b6fe051"
    sha256 cellar: :any, arm64_linux:       "69725fd91e52b291f99e8a3ccd649302ab0e94b2c09696c66f5cd27a3e7d06c1"
    sha256 cellar: :any, x86_64_linux:      "ab04c156686096645dbb65e6817268ecf4a23a6d8e3c9471166a74a52802a474"
  end

  depends_on "esbuild"
  depends_on "node"

  on_linux do
    depends_on "libxcb"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # `--ignore-scripts` leaves a marker that makes the launcher write into the read-only keg
    system "node", libexec/"lib/node_modules/openclaw/scripts/postinstall-bundled-plugins.mjs"

    node_modules = libexec/"lib/node_modules/openclaw/node_modules/"

    # sqlite-vec falls back cleanly when the native extension is unavailable.
    # Remove macOS pre-built dylibs that fail Homebrew bottle linkage fixups.
    node_modules.glob("sqlite-vec-darwin-*").each { |dir| rm_r(dir) } if OS.mac?

    # Remove incompatible pre-built binaries (non-native architectures
    # and GPU variants requiring CUDA/Vulkan)
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    platform = OS.linux? ? "linux" : "mac"
    target = "#{platform}-#{arch}"

    node_modules.glob("tree-sitter-bash/prebuilds/*").each do |dir|
      rm_r(dir) if dir.basename.to_s != target
    end

    node_modules.glob("@node-llama-cpp/*").each do |dir|
      basename = dir.basename.to_s
      next if basename.start_with?(target) &&
              basename.exclude?("cuda") &&
              basename.exclude?("vulkan")

      rm_r(dir)
    end

    os = OS.kernel_name.downcase
    node_modules.glob("@earendil-works/pi-tui/native/**/prebuilds/*").each do |dir|
      basename = dir.basename.to_s
      rm_r(dir) if basename != "#{os}-#{arch}"
    end

    # Rebuild the X11 clipboard helper against our `libxcb`
    system "bash", node_modules/"@earendil-works/pi-tui/native/linux/build.sh" if OS.linux?

    # koffi binaries moved to `@koromix/koffi-*`, which also ships a musl build
    node_modules.glob("@koromix/koffi-*/*").each do |dir|
      rm_r(dir) if dir.directory? && dir.basename.to_s != "#{os}_#{arch}"
    end

    # Unusable prebuilt: patching it for X11 rpaths or thinning the fat Mach-O breaks its pinned digest
    node_modules.glob("@trycua/cua-driver-*").each { |dir| rm_r(dir) }

    # Remove prebuilt executables
    rm_r node_modules/"@esbuild"

    os = OS.mac? ? "darwin" : "linux"

    libexec.glob("lib/node_modules/openclaw/dist/extensions/beam/native/*") do |dir|
      basename = dir.basename.to_s
      rm_r(dir) if basename != "#{os}-#{arch}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openclaw --version")

    output = shell_output("#{bin}/openclaw status")
    assert_match "OpenClaw status", output
  end
end
