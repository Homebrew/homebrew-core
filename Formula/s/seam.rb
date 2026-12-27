class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.73.1.tgz"
  sha256 "23ff1bf0e2f545111458168b9418218d40d88e3a4814a67daca18b367b32dd34"
  license "MIT"

  bottle do
    manifest_sha256 "8b1f1f061f63f40b75f1c29c5c7bc979213a65198873fc54a7a71d3a972cc27d"
    sha256 cellar: :any_skip_relocation, all: "2b064db2f853e921aa84f0723d2cd38b519bc13c07ffd99c4488e605f63437f6"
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
