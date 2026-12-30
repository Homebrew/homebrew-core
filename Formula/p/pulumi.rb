class Pulumi < Formula
  desc "Cloud native development platform"
  homepage "https://www.pulumi.com/"
  url "https://github.com/pulumi/pulumi.git",
      tag:      "v3.284.0",
      revision: "e10640860d0d8467493599757fc419ef48b5915a"
  license "Apache-2.0"
  head "https://github.com/pulumi/pulumi.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "f42cdb7d116e165264dcfc9ed4023dde5a98fe89c826ebaac4279cfd8a73c69d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "febd956c907e455e2d04bb87d17a31a979d4b303c232cd29a47c33ecd6392129"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5463a28dc2a75ad71c907d7d4fd7447232363bec5ce6cd1d1177a2080c77f285"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "efec8b84fb0477b1c798fc897a2acfec4aa26f08a72513b3adde1d6bfa6a0d9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0bed78338bcadc3749b29e8c7b7fb71bf8028c29644def09ff5dc54d284e69f7"
    sha256 cellar: :any,                 x86_64_linux:      "6fefd45755a4d9f94784cb45bba565ce748f6b935879f1d738b61ead980fe1d7"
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
