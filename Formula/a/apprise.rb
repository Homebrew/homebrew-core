class Apprise < Formula
  include Language::Python::Virtualenv

  desc "Send notifications from the command-line to popular notification services"
  homepage "https://pypi.org/project/apprise/"
  url "https://files.pythonhosted.org/packages/df/91/73a4321c4c75f2bd433ddbde6b4976f223e601eab6897471447eee9d3aee/apprise-2.4.0.tar.gz"
  sha256 "972116d8ca674512b2e5408ad2d39200d887db4dd5861c711f0ccca2ba24305b"
  license "BSD-3-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "90e3361fb6c65fd7fc82b9b068365f3c42a50f24badc245d26c4403f47107985"
    sha256 cellar: :any, arm64_golden_gate: "fc6a6d55d5292c9db9737cd61c10ffc530e12bd6911dee156fa347e8fa087dcc"
    sha256 cellar: :any, arm64_tahoe:       "98f72bcc32cf9e7eacc549fd9fe7d1e2ee5977ad3b1fff2aae31a0aa40f32674"
    sha256 cellar: :any, arm64_sequoia:     "8fd80b8d365a644f39632ff80502553623c6115c987602d17dc5f507731b15f2"
    sha256 cellar: :any, arm64_linux:       "abec28e115f75019fa42111f475f302d216325beeb2100c49114109511005b92"
    sha256 cellar: :any, x86_64_linux:      "ed2e2c28ec126afba7317bc89291a16f7495ce946767d18fc8b2964eb2acf6c0"
  end

  depends_on "pkgconf" => :build
  depends_on "certifi"
  depends_on "hidapi"
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages extra_packages: "hidapi", exclude_packages: "certifi"

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "hidapi" do
    url "https://files.pythonhosted.org/packages/c0/9a/ee9ba032dd4461652ed0e4b58db9da04a6747f79a5841a0c0fc5ae1def67/hidapi-0.16.0.tar.gz"
    sha256 "b5c05863d2beacd47a859b2ea161852e5b7e08ef18430fe8f305ec5283132cdc"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "markdown" do
    url "https://files.pythonhosted.org/packages/1c/ff/8644daa33bfdf552c9cfec8d1fc2c690f57a347808f62c406ac6557329c2/markdown-3.11.4.tar.gz"
    sha256 "c911a757f33d64a2578bed2d20c57e007b2aedd8a67bceabd593b31143d54ead"
  end

  resource "oauthlib" do
    url "https://files.pythonhosted.org/packages/33/17/2bb072de0b990303c985f26869fd47bb179024a051f47e7f9d208eb92f8e/oauthlib-4.0.1.tar.gz"
    sha256 "3d73febdb6faa00f277c81fb04be7b7586fb96fc3b7f0b9c772dada69a25ede7"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-oauthlib" do
    url "https://files.pythonhosted.org/packages/42/f2/05f29bc3913aea15eb670be136045bf5c5bbf4b99ecb839da9b422bb2c85/requests-oauthlib-2.0.0.tar.gz"
    sha256 "b3dffaebd884d8cd778494369603a9e7b58d29111bf6b41bdc2dcd87203af4e9"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  allow_network_access! :build

  def install
    ENV["HIDAPI_SYSTEM_HIDAPI"] = ENV["HIDAPI_WITH_LIBUSB"] = "1"
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"apprise", shell_parameter_format: :click)
  end

  test do
    # Check that the blink(1) plugin is enabled without requiring USB hardware.
    assert_match "blink1://", shell_output("#{bin}/apprise --details")

    # Setup a custom notifier that can be passed in as a plugin
    file = testpath/"brewtest_notifier.py"
    file.write <<~PYTHON
      from apprise.decorators import notify

      @notify(on="brewtest")
      def my_wrapper(body, title, *args, **kwargs):
        # A simple test - print to screen
        print("{}: {}".format(title, body))
    PYTHON

    charset = Array("A".."Z") + Array("a".."z") + Array(0..9)
    title = charset.sample(32).join
    body = charset.sample(256).join

    # Run the custom notifier and make sure the output matches the expected value
    assert_match "#{title}: #{body}",
      shell_output("#{bin}/apprise -P \"#{file}\" -t \"#{title}\" -b \"#{body}\" \"brewtest://\" 2>&1")
  end
end
