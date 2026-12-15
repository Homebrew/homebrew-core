class Gickup < Formula
  desc "Backup all your repositories with Ease"
  homepage "https://cooperspencer.github.io/gickup-documentation/"
  url "https://github.com/cooperspencer/gickup/archive/refs/tags/v0.10.48.tar.gz"
  sha256 "234348171f531ea750c6e40d6c86734cec32f7bdc7612905e1aa8a3de8ce928a"
  license "Apache-2.0"
  head "https://github.com/cooperspencer/gickup.git", branch: "main"

  bottle do
    manifest_sha256 "664ca9b728f2b7f58468664d4bfb2502867323e6a73be3a94a56a5a725a65019"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4fdf66acae966774066013ef5667b33b0e5be8d16727f8012b2eb4a06cfce808"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f700e79335e3cb08d4bb0f1f3ad8b1cc2c82b9fd823154df96a322f9e756071e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f9a063d98180531497c4ec9ab70b72db9ddecc05468acba96ef84876ab5cbf6e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d26564ab85a64ab2bfa6047e11fc817dbb201bcabdbe7a843de4e24933cb8243"
    sha256 cellar: :any,                 x86_64_linux:      "3874588421b42237d6ab478292b5d791083a957acaec7b014a04afa6da8c1781"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"conf.yml").write <<~YAML
      source:
        github:
          - token: brewtest-token
            user: Brew Test
            username: brewtest
            password: testpass
            ssh: true
    YAML

    output = shell_output("#{bin}/gickup --dryrun 2>&1", 1)
    assert_match "grabbing the repositories from Brew Test", output

    assert_match version.to_s, shell_output("#{bin}/gickup --version")
  end
end
