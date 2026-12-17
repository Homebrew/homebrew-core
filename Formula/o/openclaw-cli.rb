class OpenclawCli < Formula
  desc "Your own personal AI assistant"
  homepage "https://openclaw.ai/"
  url "https://registry.npmjs.org/openclaw/-/openclaw-2026.12.13.tgz"
  sha256 "ef1ccd7228bba9786735dcc0bdaee5e75b20a56349a76a3ffefa14ded3661a20"
  license "MIT"

  bottle do
    manifest_sha256 "6b1f1459ac4b1307cc258ca1fcc0a83dae57a0a62235fa2ea8c81f61c86d8e6e"
    sha256               arm64_golden_gate: "6d224e9277ad31f6bff79144cd149cf83a0d307dcc44cb3846c9c705e01cbf6f"
    sha256               arm64_tahoe:       "6d224e9277ad31f6bff79144cd149cf83a0d307dcc44cb3846c9c705e01cbf6f"
    sha256               arm64_sequoia:     "6d224e9277ad31f6bff79144cd149cf83a0d307dcc44cb3846c9c705e01cbf6f"
    sha256 cellar: :any, arm64_linux:       "772451b0e009a883f426a9b930902683e4cc082dc214bdec525bb5d928452393"
    sha256 cellar: :any, x86_64_linux:      "5b30e0134c6fb6ced308bdeb30df7f8aab33a0cc07e9ebc2fbdeaa9a0ce9742d"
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
