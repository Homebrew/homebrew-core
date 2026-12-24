class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.71.0.tgz"
  sha256 "869506f0636e826a21af5f86394e060fd7347dac0a67f01e02eb2a182ca017da"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "c7fad27250aa30292e84f39a51a9aaab91ed8be1afa9e970a25cfc517ed81e14"
    sha256 cellar: :any_skip_relocation, all: "37aded1400702712ec8fc0cd8968f2e0c2264181c84c8b1f078ebae983fead53"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    # Optional dependencies include `@anthropic-ai` packages
    # which uses proprietary license.
    system "npm", "install", "--omit=optional", "--omit=dev", "--legacy-peer-deps", *std_npm_args(prefix: false)
  end

  def install
    (libexec/"seam").install Dir["*"] # exclude .brew_home
    cd libexec/"seam" do
      with_env(npm_config_prefix: libexec) do
        system "npm", "link"
      end
    end

    bin.install_symlink libexec.glob("bin/*")

    generate_completions_from_executable bin/"seam",
                                         "completion",
                                         "--loader",
                                         base_name: "seam"
  end

  test do
    output = shell_output("#{bin}/seam workspaces list 2>&1", 1)
    assert_includes output, "seam login"
    assert_match version.to_s, shell_output("#{bin}/seam --version")
    refute_path_exists libexec/"seam/node_modules/@anthropic-ai"
  end
end
