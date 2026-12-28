class OpenclawCli < Formula
  desc "Your own personal AI assistant"
  homepage "https://openclaw.ai/"
  url "https://registry.npmjs.org/openclaw/-/openclaw-2026.12.22.tgz"
  sha256 "136fd038c3e9a30df450fe9d80b964b44ea002589d91ff1e740fdab5b8c88e88"
  license "MIT"

  bottle do
    manifest_sha256 "994ca1ba229477cf2245e7ee8fbb647de3eea5ed06d343f4df681e45ba383181"
    sha256               arm64_golden_gate: "f2558a4b7d87d35c492ef77559743c5721ab89e2cd313a0a8f7a59160a6bd5cb"
    sha256               arm64_tahoe:       "f2558a4b7d87d35c492ef77559743c5721ab89e2cd313a0a8f7a59160a6bd5cb"
    sha256               arm64_sequoia:     "f2558a4b7d87d35c492ef77559743c5721ab89e2cd313a0a8f7a59160a6bd5cb"
    sha256 cellar: :any, arm64_linux:       "122fb248a5e0548b4b876e0ac93ad1f5efe3f7483825874e6bfdbd3575328fc2"
    sha256 cellar: :any, x86_64_linux:      "f7ed5790a4bc77ed0769403f4d6fb6aae3eb72b4e59f099cae1abf8d7757581c"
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
