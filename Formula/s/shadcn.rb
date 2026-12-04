class Shadcn < Formula
  desc "CLI for adding components to your project"
  homepage "https://ui.shadcn.com"
  url "https://registry.npmjs.org/shadcn/-/shadcn-4.24.0.tgz"
  sha256 "aeeb47d4ed8e71b1ea155852a97d8073ab3465b8d3cd6b331331e87e9fb13f73"
  license "MIT"

  bottle do
    manifest_sha256 "b4948a8b85f48f80a08aab95abd7cd068f3e7e931298d87636832c818afc6ae1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "addcdd235a19637fb9da102841c274b913baeff207b0ecc75742878cbdcdfab4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "addcdd235a19637fb9da102841c274b913baeff207b0ecc75742878cbdcdfab4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "addcdd235a19637fb9da102841c274b913baeff207b0ecc75742878cbdcdfab4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d5f87a1f6ec3b109251582fb6b94fca74a48492a8d9e921fd8d045514d67d6ea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d5f87a1f6ec3b109251582fb6b94fca74a48492a8d9e921fd8d045514d67d6ea"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shadcn --version")

    pipe_output = pipe_output("#{bin}/shadcn init -d 2>&1", "brew\n")
    assert_match "Project initialization completed.", pipe_output
    assert_path_exists "#{testpath}/brew/components.json"
  end
end
