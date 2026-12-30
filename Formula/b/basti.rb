class Basti < Formula
  desc "Securely connect to RDS, Elasticache, and other AWS resources in VPCs"
  homepage "https://www.basti.app"
  url "https://registry.npmjs.org/basti/-/basti-1.8.2.tgz"
  sha256 "029b6f0ec91e10f121582061ded0c836174520b10ead0e30a9555dfa0f03655c"
  license "MIT"

  bottle do
    manifest_sha256 "ade6870210f663ab577012c992741df1285de77a522e477f266d41bba486086c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53d6027469728be49c4321cee4ad1f900bcfcdf0fa4202ebad0a6b5dc1466aeb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53d6027469728be49c4321cee4ad1f900bcfcdf0fa4202ebad0a6b5dc1466aeb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53d6027469728be49c4321cee4ad1f900bcfcdf0fa4202ebad0a6b5dc1466aeb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0ccff4374ec10ed7fd4eef34b09c3eb480d113b87dbc0a346f85ae70b096932"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c73e76c6d7a0fd237a6028c8657e6adcc21dfb6bf26adec91a4cb0b0bcf90398"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binary, session-manager-plugin
    node_modules = libexec/"lib/node_modules/basti/node_modules"
    node_modules.glob("basti-session-manager-binary-*/*").each do |f|
      next if f.arch == Hardware::CPU.arch

      rm f
    end

    generate_completions_from_executable(bin/"basti", "completion",
                                            shells:                 [:bash, :zsh],
                                            shell_parameter_format: :none)
  end

  test do
    output = shell_output("#{bin}/basti cleanup")
    assert_match "No Basti-managed resources found in your account", output

    assert_match version.to_s, shell_output("#{bin}/basti --version")
  end
end
