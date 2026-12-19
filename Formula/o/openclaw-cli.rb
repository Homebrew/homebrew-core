class OpenclawCli < Formula
  desc "Your own personal AI assistant"
  homepage "https://openclaw.ai/"
  url "https://registry.npmjs.org/openclaw/-/openclaw-2026.12.15.tgz"
  sha256 "f3c2226cf0a3c116ea5a6067aeeca4709db6dbe8d99c660aab1fece3c3635b7a"
  license "MIT"

  bottle do
    manifest_sha256 "a96c277af1cc811e12ff96f6878009cdcdc6a0d8a35b774431492daa1516f6f7"
    sha256               arm64_golden_gate: "8646cbff9a992bdd27e02d665a11448d5ff79c2db50e0fe73f47fd541c4c1f53"
    sha256               arm64_tahoe:       "8646cbff9a992bdd27e02d665a11448d5ff79c2db50e0fe73f47fd541c4c1f53"
    sha256               arm64_sequoia:     "8646cbff9a992bdd27e02d665a11448d5ff79c2db50e0fe73f47fd541c4c1f53"
    sha256 cellar: :any, arm64_linux:       "5df9e31b59f7aa1824f923d566ecad07a1ac4b76ff757dc13471800df8411be0"
    sha256 cellar: :any, x86_64_linux:      "6ab6a34c5100db6876db4aa27308ce51a4837d26ac04098d234b7425b31c90ac"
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
