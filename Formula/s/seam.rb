class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.73.0.tgz"
  sha256 "00f801836a21f07e1e6f14ef527d3cdcbefee2693451b3d370ad7b448d0cff6e"
  license "MIT"

  bottle do
    manifest_sha256 "d6c1768efaf7582dca1c4ecb0da08d85de42e249f1b238ba838b9554885bea90"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44f5d456e75e8e183e8fbf463a83464e2edf0979a47a3890f3fc59905f95f229"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44f5d456e75e8e183e8fbf463a83464e2edf0979a47a3890f3fc59905f95f229"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44f5d456e75e8e183e8fbf463a83464e2edf0979a47a3890f3fc59905f95f229"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f373f706b6545b80a942ec1f70da8f87ff37e9ed68b14daf9794809da6828e2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8f373f706b6545b80a942ec1f70da8f87ff37e9ed68b14daf9794809da6828e2"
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
