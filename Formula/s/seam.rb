class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.72.0.tgz"
  sha256 "ce6e407ff94c0d45b1b016480e45fb3ade519264fd5f191d053255921e2b5875"
  license "MIT"

  bottle do
    manifest_sha256 "375ad179ad9482bea2ffe9e585151a8327217f8a3161d5fc3945b0fe26e6d444"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f64cab5f1fa34e5138f19a6d8949b00963c7da4a08e06aa2d73789fd673f551"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f64cab5f1fa34e5138f19a6d8949b00963c7da4a08e06aa2d73789fd673f551"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f64cab5f1fa34e5138f19a6d8949b00963c7da4a08e06aa2d73789fd673f551"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "820892f08ef687c309010e3c86b4dfe9b31d45be94edf0ac800ebbc358e148cd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "820892f08ef687c309010e3c86b4dfe9b31d45be94edf0ac800ebbc358e148cd"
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
