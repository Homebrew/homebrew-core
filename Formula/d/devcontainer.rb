class Devcontainer < Formula
  desc "Reference implementation for the Development Containers specification"
  homepage "https://containers.dev"
  url "https://registry.npmjs.org/@devcontainers/cli/-/cli-0.92.0.tgz"
  sha256 "377d0455fd852e5b0055a27ea7e0067c9ca3dac726e0e36506cd5a69d54998fb"
  license "MIT"

  bottle do
    manifest_sha256 "a46c4f46031d3cf1a22219f997f1573dc7f59f250363b623e6759dd6c45bcd9e"
    sha256 cellar: :any_skip_relocation, all: "710042ed99636188149f13948e7d4bea78c5bb3e531339f5d7161a150a150879"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/devcontainer --version")

    ENV["DOCKER_HOST"] = File::NULL
    # Modified .devcontainer/devcontainer.json from CLI example:
    # https://github.com/devcontainers/cli#try-out-the-cli
    (testpath/".devcontainer.json").write <<~JSON
      {
        "name": "devcontainer-homebrew-test",
        "image": "mcr.microsoft.com/devcontainers/rust:0-1-bullseye"
      }
    JSON
    output = shell_output("#{bin}/devcontainer up --workspace-folder .", 1)
    assert_match '{"outcome":"error","message":"', output
  end
end
