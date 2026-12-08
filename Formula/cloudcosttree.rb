class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.35/cloudcosttree-darwin-arm64"
      sha256 "ea5a9137c26f2dc993b383e45da335378ce99eb8cb3fd3256b1ffcc008e270df"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.35/cloudcosttree-darwin-amd64"
      sha256 "7a12a9679b6c9881fbc5e6e44baa37296f0e0798ec2bf7013ad36aeef2bec0ae"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.35/cloudcosttree-linux-arm64"
      sha256 "b6f97d660ee496870cfb1885a5d075199f42c2aa12b8a8321c7b50e1ad606e8c"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.35/cloudcosttree-linux-amd64"
      sha256 "21b7e1b0a4b82538682ba9b0df12d8c696efac2c1a9413a57da519d046a92091"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.35/prices.json"
    sha256 "ac33cd50e76ae5c48ab3b22e750410505de5abd6c6675002a8ad62e8f1741bed"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
