class Openspec < Formula
  desc "Spec-driven development (SDD) for AI coding assistants"
  homepage "https://openspec.dev/"
  url "https://registry.npmjs.org/@fission-ai/openspec/-/openspec-2.3.0.tgz"
  sha256 "34d86d3a2e4f9104493a2d8c31093fd8bc52a6016edb088d073e7c679b3c54b0"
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
