class Tweakcc < Formula
  desc "Customize your Claude Code themes, thinking verbs, and more"
  homepage "https://github.com/Piebald-AI/tweakcc"
  url "https://registry.npmjs.org/tweakcc/-/tweakcc-4.5.0.tgz"
  sha256 "145d7f646f1309852bb9d606191db40a30e198470d41fec0681200dc5435ba94"
  license "MIT"

  bottle do
    manifest_sha256 "0ebe6adf7a64bac879d641a627066dbfefd457718efbb2044081231964cf4de8"
    sha256 cellar: :any,                 arm64_golden_gate: "efb8c7c223b49c4c3562f92908219f28653c51ef7dbc88d75c0f204630b8c249"
    sha256 cellar: :any,                 arm64_tahoe:       "efb8c7c223b49c4c3562f92908219f28653c51ef7dbc88d75c0f204630b8c249"
    sha256 cellar: :any,                 arm64_sequoia:     "efb8c7c223b49c4c3562f92908219f28653c51ef7dbc88d75c0f204630b8c249"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "248ea1c8c78e850ac81a6c170dc21fbc373b1f6e1beb8771ed1f0554a346a52c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "571a663b5f9ac8be2eee8a8c2dc5b06b602014421dbe188a2caa557c3390b339"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove binaries for other architectures and musl
    os = OS.linux? ? "linux" : "darwin"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    node_modules = libexec/"lib/node_modules/tweakcc/node_modules"
    prebuilds = node_modules/"node-lief/prebuilds"
    prebuilds.children.each do |d|
      next unless d.directory?

      rm_r d if d.basename.to_s != "#{os}-#{arch}"
    end
    rm prebuilds/"#{os}-#{arch}/node-lief.musl.node" if OS.linux?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tweakcc --version")

    output = shell_output("#{bin}/tweakcc --apply 2>&1", 1)
    assert_match "Applying saved customizations to Claude Code", output
  end
end
