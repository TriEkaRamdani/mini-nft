// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * ProfileNFT
 * - Simple ERC721 with auto-increment tokenId
 * - ERC2981 royalties (default royalty settable by owner)
 * - Owner-only mint (you can change to public minting / allowlist as needed)
 * - Withdraw function sends contract balance to fee recipient or owner
 */
contract ProfileNFT is ERC721, ERC2981, Ownable {
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIdCounter;

    string private _baseTokenURI;

    // optional metadata per token (not required but handy)
    mapping(uint256 => string) public tokenMetadataURI;

    constructor(
        string memory name_,
        string memory symbol_,
        string memory baseTokenURI_,
        address royaltyRecipient,
        uint96 royaltyBps // in basis points (10000 = 100%)
    ) ERC721(name_, symbol_) {
        _baseTokenURI = baseTokenURI_;
        if (royaltyRecipient != address(0)) {
            _setDefaultRoyalty(royaltyRecipient, royaltyBps);
        }
    }

    /**
     * @dev Owner-only mint to `to`. Returns tokenId
     */
    function mintTo(address to, string memory metadataURI) external onlyOwner returns (uint256) {
        _tokenIdCounter.increment();
        uint256 tokenId = _tokenIdCounter.current();
        _safeMint(to, tokenId);
        if (bytes(metadataURI).length > 0) {
            tokenMetadataURI[tokenId] = metadataURI;
        }
        return tokenId;
    }

    /**
     * @dev Convenience mint that mints to owner
     */
    function mint(string memory metadataURI) external onlyOwner returns (uint256) {
        return mintTo(owner(), metadataURI);
    }

    function setBaseURI(string memory baseURI) external onlyOwner {
        _baseTokenURI = baseURI;
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    // ERC2981 royalty interface
    function setDefaultRoyalty(address receiver, uint96 feeNumerator) external onlyOwner {
        _setDefaultRoyalty(receiver, feeNumerator);
    }

    function deleteDefaultRoyalty() external onlyOwner {
        _deleteDefaultRoyalty();
    }

    // Allow owner to withdraw funds (sales) to specified recipient
    function withdraw(address payable recipient) external onlyOwner {
        require(recipient != address(0), "invalid recipient");
        uint256 bal = address(this).balance;
        require(bal > 0, "no balance");
        (bool sent, ) = recipient.call{value: bal}('');
        require(sent, "withdraw failed");
    }

    // The following functions are overrides required by Solidity.
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
