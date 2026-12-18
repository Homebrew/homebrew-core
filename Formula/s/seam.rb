class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.69.0.tgz"
  sha256 "c2b7f416b1bbd17fc028b9417ee6ea602b25a12877ce6cebada5e7832296c6e4"
  license "MIT"

  bottle do
    manifest_sha256 "81e1fc558f203031a53047ac6b721bf07cf770ff86d9955a4824517752b83974"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6d382e7069b55a0897037e31d3fefb6b560833e787109137a231b5360ff42f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8dd8a32ea2026f16f1a962b64e25d2750f28ba0989cfdd03b07657d202dc71f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db74ef1380b77a222415c3d26bf179477998fa0d1f0d86a9bee44930833af26d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "06ce25481919267afb19933977d5f3858a97c9e4adc4fc19383a71c9a1c649b6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a49918159fd791ff3fd13b9ec7e8417e075b893cca4540cdf42db96dca27f1e0"
  end

  depends_on "node"

  def install
    # Optional dependencies include `@anthropic-ai` packages
    # which uses proprietary license.
    (libexec/"seam").install buildpath.children
    cd libexec/"seam" do
      system "npm", "install", "--omit=optional", "--omit=dev", "--legacy-peer-deps", *std_npm_args(prefix: false)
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
