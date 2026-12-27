class Devcontainer < Formula
  desc "Reference implementation for the Development Containers specification"
  homepage "https://containers.dev"
  url "https://registry.npmjs.org/@devcontainers/cli/-/cli-0.93.0.tgz"
  sha256 "96000b6035ba7052213827f7ee0cefa30fb29531f7485384dfe7b1da3d5556d9"
  license "MIT"

  bottle do
    manifest_sha256 "df060591356d42b5c1ae163397ee892dd4cf821f728233c65e2b225119c0869a"
    sha256 cellar: :any_skip_relocation, all: "054eafda26fd41a134f66046bd0df6af221fa06a30eeb520d5a190d1971bb451"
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
