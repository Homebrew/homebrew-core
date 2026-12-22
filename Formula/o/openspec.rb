class Openspec < Formula
  desc "Spec-driven development (SDD) for AI coding assistants"
  homepage "https://openspec.dev/"
  url "https://registry.npmjs.org/@fission-ai/openspec/-/openspec-2.4.2.tgz"
  sha256 "310de1f7a71a674aa4573ad4a34b06bc4e9ee5951e4a29d2e0ebbd6ff7ecac3d"
  license "MIT"

  bottle do
    manifest_sha256 "2bd093d9c3c948a58c9c1afe93be01f34f301442e94921afa3e2e34a0b80b12a"
    sha256 cellar: :any_skip_relocation, all: "d7b2666a5c44e0a5b84661bb9342efa62bb027e9f47ec2037b5365ec65f583f7"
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
