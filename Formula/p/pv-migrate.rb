class PvMigrate < Formula
  desc "CLI tool to migrate or backup/restore Kubernetes persistent volumes"
  homepage "https://github.com/utkuozdemir/pv-migrate"
  url "https://github.com/utkuozdemir/pv-migrate/archive/refs/tags/v3.8.1.tar.gz"
  sha256 "6a024e404fcb7cae732a685a701ff81bf8d781d360d1494a038ad63961896f79"
  license "Apache-2.0"
  head "https://github.com/utkuozdemir/pv-migrate.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "915b26d27bfa9ec1829d33838e8c407d16329524f8d34a329d755c7033010adf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "207a9c964049545885faa4bb240db3e30b3574e8648dc15178c77845114ce754"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24582ef57f97c939377bcdd1ae7573d33b171cdfe35249acd76b9e7b62276c86"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a05836bcb27e25292b2a0c25c2b8b894afc0be0593893129df8030d4edccc5a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "00ecf93661621eb58de486c189af454feb967887465ef982ba62234a99b82b9a"
    sha256 cellar: :any,                 x86_64_linux:      "4b6f654551da4b4b81cb924ce47ed62fc72fa1180e748abfc4abca3478807bf7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pv-migrate"

    generate_completions_from_executable(bin/"pv-migrate", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pv-migrate --version")
    output = shell_output("#{bin}/pv-migrate migrate 2>&1", 1)
    assert_match "source", output.downcase
  end
end
