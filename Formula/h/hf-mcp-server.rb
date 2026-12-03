class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.3.tgz"
  sha256 "157ea73ba3b8d3cd731d21e07e8ff68a9d5776e95913ca1d5bb8640ab4ea1c67"
  license "MIT"

  bottle do
    manifest_sha256 "451425bbb57b1ad72253e007f9757513b5ecb0bccd2434a0bf6db8fa8e81788a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "531268bcffe21b1d9718cb81450fdefd349282b78b561ba29e456e7b30dcbef7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "531268bcffe21b1d9718cb81450fdefd349282b78b561ba29e456e7b30dcbef7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "531268bcffe21b1d9718cb81450fdefd349282b78b561ba29e456e7b30dcbef7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e595714c04581f19f5f848ea4d6f9a8493fe1b72815e61ff414d250505ec0401"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e595714c04581f19f5f848ea4d6f9a8493fe1b72815e61ff414d250505ec0401"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@llmindset/hf-mcp-server/node_modules"
    # Remove incompatible and unneeded Bun binaries.
    rm_r(node_modules.glob("@oven/bun-*"))
    # Remove dev-mode-only bundler and CSS-toolchain prebuilts.
    prebuilts = %w[
      @rollup/rollup
      @rolldown/binding
      @tailwindcss/oxide
      lightningcss
      vite/node_modules/lightningcss
    ]
    rm_r(node_modules.glob("{#{prebuilts.join(",")}}-*"))

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    ENV["TRANSPORT"] = "stdio"
    ENV["DEFAULT_HF_TOKEN"] = "hf_testtoken"

    output_log = testpath/"output.log"
    with_test_process(bin/"hf-mcp-server", [:out, :err] => output_log.to_s) do
      # The first `node` launch on macOS CI VMs can spend 20+ seconds in dyld
      90.times do
        break if output_log.read.include?("Failed to authenticate with Hugging Face API")

        sleep 1
      end
      assert_match "Failed to authenticate with Hugging Face API", output_log.read
    end
  end
end
