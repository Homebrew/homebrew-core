class OpenclawCli < Formula
  desc "Your own personal AI assistant"
  homepage "https://openclaw.ai/"
  url "https://registry.npmjs.org/openclaw/-/openclaw-2026.12.6.tgz"
  sha256 "e11bfa222fff442410151af0164e05ff792ef7508d57232a6c99bc835b6e3890"
  license "MIT"

  bottle do
    manifest_sha256 "df05fe620b5c91caacf0c93e759039a8971bc86f99d9f15883a844059d0ed7fd"
    sha256               arm64_golden_gate: "5fe4f2f6b18f2790df4bedd4f49a6c2501eaf12b1b2167fa6e5af8dec2477803"
    sha256               arm64_tahoe:       "5fe4f2f6b18f2790df4bedd4f49a6c2501eaf12b1b2167fa6e5af8dec2477803"
    sha256               arm64_sequoia:     "5fe4f2f6b18f2790df4bedd4f49a6c2501eaf12b1b2167fa6e5af8dec2477803"
    sha256 cellar: :any, arm64_linux:       "c37010e4895f3016d3f8e85f2c9a8d23fd6922153fb978b09a07d2632d15beba"
    sha256 cellar: :any, x86_64_linux:      "63aca034ce49ec07f4c24ad54d1b0326eaebd062620bb264b298563d4608919c"
  end

  depends_on "esbuild"
  depends_on "node"

  on_linux do
    depends_on "libxcb"
  end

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
