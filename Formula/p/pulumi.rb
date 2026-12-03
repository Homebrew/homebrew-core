class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.279.0",
      revision: "ccd1f29bef33f36070b80df94b568eb8535d6272"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "2eda852bf63ae6b481609ce96450459dff4c806e406a87ba0cc394ccf5968f62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d1cf0e35a4f3c97e9eecafad4ad11f80560a034fa92a6ea625ac1abca70e71cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22357f1424c8221d13767fc05eb33112723bba638b455cea0ddf3d55b4eddb36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e98f9b48c82cdd282c06d7205294aafcff167e5d0e41aa9381acfa7794b74226"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7d16a784a95d0f28a29e1cd74cabe130a145a6da5ec67424c5dc030548962d6d"
    sha256 cellar: :any,                 x86_64_linux:      "c0c66bd6ca51d9571c913f96e2a9a6985391b2e22bc3b71710b7713cfd8c5666"
  end

  depends_on "go" => :build

  def install
    cd "./sdk" do
      system "go", "mod", "download"
    end

    cd "./pkg" do
      system "go", "mod", "download"
    end

    system "make", "brew"

    bin.install Dir["#{ENV["GOPATH"]}/bin/pulumi*"]

    # Install shell completions
    generate_completions_from_executable(bin/"pulumi", "gen-completion")
  end

  test do
    ENV["PULUMI_ACCESS_TOKEN"] = "local://"
    ENV["PULUMI_HOME"] = testpath

    (testpath/"template/Pulumi.yaml").write <<~YAML
      name: ${PROJECT}
      description: ${DESCRIPTION}
      runtime: nodejs
      template:
        description: minimal test template
    YAML
    (testpath/"template/index.ts").write "console.log(\"hi\");\n"

    assert_match "Your new project is ready to go!",
                 shell_output("#{bin}/pulumi new #{testpath}/template --generate-only --force --yes")
    assert_path_exists testpath/"index.ts"
  end
end
