class Openspec < Formula
  desc "Spec-driven development (SDD) for AI coding assistants"
  homepage "https://openspec.dev/"
  url "https://registry.npmjs.org/@fission-ai/openspec/-/openspec-2.4.0.tgz"
  sha256 "ba1d5954b949a585c8d76215f867effe23e16dff239a906c8282adedfd2a28e9"
  license "MIT"

  bottle do
    manifest_sha256 "146f5f400e16588c61859fa07237f4da81cdb31cf1032b546ad37fe6926c0b37"
    sha256 cellar: :any_skip_relocation, all: "7ff6fc1736dbbddf70e343687e86d59776a0779b603149598a766abb0bb0c92f"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build an `:all` bottle
    inreplace libexec/"lib/node_modules/@fission-ai/openspec/dist/core/completions/installers/bash-installer.js",
              "/opt/homebrew", HOMEBREW_PREFIX

    generate_completions_from_executable(bin/"openspec", "completion", "generate")
  end

  test do
    system bin/"openspec", "init", "--tools", "none"
    assert_path_exists testpath/"openspec/changes"
    assert_path_exists testpath/"openspec/specs"
  end
end
