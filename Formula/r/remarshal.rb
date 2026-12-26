class Remarshal < Formula
  include Language::Python::Virtualenv

  desc "Convert between TOML, YAML and JSON"
  homepage "https://github.com/remarshal-project/remarshal"
  url "https://files.pythonhosted.org/packages/4b/7d/bac195ebe0464907c75f81b69f03c3c8e10ba6af5791dac7c337f12ee7b2/remarshal-2.1.5.tar.gz"
  sha256 "4e1283b7f8be4a6ea76cae078c4096c1c66b4feacae91d6b7ac7e1563965c935"
  license "MIT"
  head "https://github.com/remarshal-project/remarshal.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "1333855aac1eaa2ee647699d97a1269e391aab1c54ecad00675175b13a620e57"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0b6c25d2667bd00593415155fa5a8a80ddc22b4ebfacefc870dd448ed9219698"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c27c6585ced0c8ba2d95be74405e5b8dfbd98fa94931a0e9e6727717e0cb82ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f4122c3ddc738739c1f62a834bb9e8ea4db8d5e60f1f3a1aceaca9b67903102"
    sha256 cellar: :any,                 arm64_linux:       "2d89bf9164c508b1bb8847355735fb63f21b488ceb09e2cf5f6921897cdb947a"
    sha256 cellar: :any,                 x86_64_linux:      "68366c4cbeab6c302cd31706c72953624361642eeb564d78cd2ea7798c7ce50b"
  end

  depends_on "python@3.15"

  conflicts_with "msgpack-tools", because: "both install 'json2msgpack' binary"
  conflicts_with "toml2json", because: "both install `toml2json` binaries"
  conflicts_with "yaml2json", because: "both install `yaml2json` binaries"

  resource "cbor2" do
    url "https://files.pythonhosted.org/packages/bd/cb/09939728be094d155b5d4ac262e39877875f5f7e36eea66beb359f647bd0/cbor2-5.9.0.tar.gz"
    sha256 "85c7a46279ac8f226e1059275221e6b3d0e370d2bb6bd0500f9780781615bcea"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "starlark" do
    url "https://files.pythonhosted.org/packages/0c/1c/f7bd41150c9ab4aa4bd02de46a0af88afa8d4da7af73e76aeb209e473ac2/starlark-0.5.0.tar.gz"
    sha256 "321e1d07dffc8c89eb37945573a59e8e4a965a6f88cb87141010fdf52478eb91"
  end

  resource "termcolor" do
    url "https://files.pythonhosted.org/packages/ec/5c/8e81131dd555c64be29dd764533d6ad6ea716416f0c8818bf11d2ab87516/termcolor-3.4.0.tar.gz"
    sha256 "06089fbd67abe6b4b3547771a2119880ddec0da03b2649c4462d2b9a94b05af5"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/b0/78/9ad63712633ed3ab5cc1a648d863d7e7da371e9425e209555a0fe711b695/tomli-2.5.0.tar.gz"
    sha256 "264507556cd8b8c8e7c6ee037cdf443a463f03f4c958e57195e3d369711b8ff6"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "u-msgpack-python" do
    url "https://files.pythonhosted.org/packages/cc/c2/8a6d3a0427d5d46aca3b617fa2ca1672d4b490555bd4bfd1375b5f84fe0d/u_msgpack_python-2.9.0.tar.gz"
    sha256 "3f632940c2db108d71210795463e249b47e89a08eec0d54a5cdc1a202505ede9"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    json = <<~JSON
      {"foo.bar":"baz","qux":1}
    JSON
    yaml = <<~YAML
      foo.bar: baz
      qux: 1
    YAML
    toml = <<~TOML
      "foo.bar" = "baz"
      qux = 1
    TOML
    assert_equal yaml, pipe_output("#{bin}/remarshal -if=json -of=yaml", json, 0)
    assert_equal yaml, pipe_output("#{bin}/json2yaml", json, 0)
    assert_equal toml, pipe_output("#{bin}/remarshal -if=yaml -of=toml", yaml, 0)
    assert_equal toml, pipe_output("#{bin}/yaml2toml", yaml, 0)
    assert_equal json, pipe_output("#{bin}/remarshal -if=toml -of=json", toml, 0)
    assert_equal json, pipe_output("#{bin}/toml2json", toml, 0)
    assert_equal pipe_output("#{bin}/remarshal -if=yaml -of=msgpack", yaml, 0),
                 pipe_output("#{bin}/remarshal -if=json -of=msgpack", json, 0)

    assert_match version.to_s, shell_output("#{bin}/remarshal --version")
  end
end
