class Seam < Formula
  desc "Command-line interface (CLI) for interacting and developing with the Seam API"
  homepage "https://github.com/seamapi/cli"
  url "https://registry.npmjs.org/@seamapi/cli/-/cli-0.70.0.tgz"
  sha256 "c62ea6208bed00d9117112fcba909cd13ce085e107ce1d56b1def8bbb199de1c"
  license "MIT"

  bottle do
    manifest_sha256 "40563eeb70d64e3fa7ee9b83aee7f2783ae341e213300a81a7f80cfe0f9582e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca5a76e401f5caa10dace0ce0825c2a2c1c97f47179d45fa6daf8cd7bb097479"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc13660b60a91ff2b19d955036f41988d163f5fdf94ae85658cc199e101bc43c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "482f342bb91dd0e85dc5efdd31e26c4837eacd705ede090b5183568e30286110"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7a75e2996a3a8b681e53d06f86e672ee19154dcc67df112b7fa03d0135f6d13"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "409012f01911a7b55ae85ad2503f49bf664c05627adc25dcce6d4478e6745b87"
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
