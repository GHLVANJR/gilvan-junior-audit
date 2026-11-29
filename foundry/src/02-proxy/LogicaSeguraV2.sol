// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {LogicaSegura} from "./LogicaSegura.sol";

/// @dev Segunda implementação só para o teste de upgrade autorizado. Mesmo leiaute da v1.
contract LogicaSeguraV2 is LogicaSegura {
    function versao() public pure override returns (uint256) {
        return 2;
    }
}
