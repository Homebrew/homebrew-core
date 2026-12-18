class GoPassboltCli < Formula
  desc "CLI for passbolt"
  homepage "https://www.passbolt.com/"
  url "https://github.com/passbolt/go-passbolt-cli/archive/refs/tags/v0.5.4.tar.gz"
  sha256 "c099e2712b0d8cb16f631076ad4180b9048fc1c6d40717fc2ae4a0a80ab01f3f"
  license "MIT"
  head "https://github.com/passbolt/go-passbolt-cli.git", branch: "main"

  bottle do
    manifest_sha256 "0ad018fc4e0edf83faff6aac77a510640ae5906b02ede8ce9878d538fcbd0088"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "45b18c2330f35ba08e582104fcc9b0da3128b878c5577755585ded90ea8699e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "45b18c2330f35ba08e582104fcc9b0da3128b878c5577755585ded90ea8699e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "45b18c2330f35ba08e582104fcc9b0da3128b878c5577755585ded90ea8699e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2a28ed611e0b25b84ff151bdd1439f3811a4e43119dbedc357e871072354c112"
    sha256 cellar: :any,                 x86_64_linux:      "d78568906ec461de437a1cfa4fec2efb8035a5d2b3ec911ca73c499a2ac75755"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"passbolt")

    generate_completions_from_executable(bin/"passbolt", shell_parameter_format: :cobra)
    mkdir "man"
    system bin/"passbolt", "gendoc", "--type", "man"
    man1.install Dir["man/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/passbolt --version")
    assert_match "Error: serverAddress is not defined", shell_output("#{bin}/passbolt list user 2>&1", 1)
  end
end
