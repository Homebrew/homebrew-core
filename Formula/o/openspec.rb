class Openspec < Formula
  desc "Spec-driven development (SDD) for AI coding assistants"
  homepage "https://openspec.dev/"
  url "https://registry.npmjs.org/@fission-ai/openspec/-/openspec-2.4.2.tgz"
  sha256 "310de1f7a71a674aa4573ad4a34b06bc4e9ee5951e4a29d2e0ebbd6ff7ecac3d"
  license "MIT"

  bottle do
    manifest_sha256 "7f9c96a2d306c02490658c24ca84932b544376dde93f9848d9e14dbf91eb491c"
    sha256 cellar: :any_skip_relocation, all: "c8ddcb2c1d3eb0aaa7a6b22f444908d4d1af31f4f0fecea5141088af5f8d6f4a"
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
