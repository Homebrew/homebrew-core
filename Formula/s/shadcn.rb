class Shadcn < Formula
  desc "CLI for adding components to your project"
  homepage "https://ui.shadcn.com"
  url "https://registry.npmjs.org/shadcn/-/shadcn-4.24.1.tgz"
  sha256 "bde8515cf0a1c5f3127075f9d54ec880d66390764aa99ef6f6c8ece9ceaf80fd"
  license "MIT"

  bottle do
    manifest_sha256 "3fabee8659266db64c8fb8c8f313f29fc90d0f61019a9bf2d46c06abbc6f18ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2af6e8c42b178ca91ba7869b1e63f26755c03dea36f51e8bd4fd8ba1ea06f535"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2af6e8c42b178ca91ba7869b1e63f26755c03dea36f51e8bd4fd8ba1ea06f535"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2af6e8c42b178ca91ba7869b1e63f26755c03dea36f51e8bd4fd8ba1ea06f535"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "012b3052cfd8cfd5071abf5996077e25f09d503f0625e4d38523b9d902d9a23b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "012b3052cfd8cfd5071abf5996077e25f09d503f0625e4d38523b9d902d9a23b"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build an `:all` bottle
    inreplace libexec/"lib/node_modules/shadcn/node_modules/systeminformation/lib/osinfo.js",
              "/opt/homebrew", HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shadcn --version")

    pipe_output = pipe_output("#{bin}/shadcn init -d 2>&1", "brew\n")
    assert_match "Project initialization completed.", pipe_output
    assert_path_exists "#{testpath}/brew/components.json"
  end
end
