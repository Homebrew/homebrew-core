class Openspec < Formula
  desc "Spec-driven development (SDD) for AI coding assistants"
  homepage "https://openspec.dev/"
  url "https://registry.npmjs.org/@fission-ai/openspec/-/openspec-2.5.0.tgz"
  sha256 "75afe7085787ed10526ca31df5ef88552ce783e4baff9b010dc9239cadfdacbd"
  license "MIT"

  bottle do
    manifest_sha256 "96ae143f7297e8e86a2ecc8bb843a357f39208af42f20240c4e71ef2f088261f"
    sha256 cellar: :any_skip_relocation, all: "fed1f96752511695b2a5c8092eca0b5c5e9dd69c70cc2a493124c567288f8142"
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
