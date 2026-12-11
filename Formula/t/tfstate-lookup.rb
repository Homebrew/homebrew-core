class TfstateLookup < Formula
  desc "Lookup resource attributes in tfstate"
  homepage "https://github.com/fujiwara/tfstate-lookup"
  url "https://github.com/fujiwara/tfstate-lookup/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "372d780e5110ab607e722bcfe06dfbb4a8c1708d96445b41fa2ab3b584f8fd21"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "d9f32ecd7d37b90769365fd587290323bf25720649f068dbc6d9f1a1598e1576"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2b242dd5798c3a938216c1d10d5e5b41c560752db9dc4e50ee81a2d261f739e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2b242dd5798c3a938216c1d10d5e5b41c560752db9dc4e50ee81a2d261f739e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b2b242dd5798c3a938216c1d10d5e5b41c560752db9dc4e50ee81a2d261f739e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "389af523302bbb9d63c26e615d7b40d51917ae3062c5a1568158741132238897"
    sha256 cellar: :any,                 x86_64_linux:      "a67651bdef152ac9fae9470c7e98ac85abea224108e916b6dac21e87c9e3524a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/tfstate-lookup"
  end

  test do
    (testpath/"terraform.tfstate").write <<~JSON
      {
        "version": 4,
        "terraform_version": "1.7.2",
        "resources": []
      }
    JSON

    output = shell_output("#{bin}/tfstate-lookup -dump")
    assert_match "{}", output
  end
end
