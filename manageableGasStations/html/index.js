$("#container").hide();

// ====================================================================================================
// ====================================== LISTENERS FROM LUA ==========================================
// ====================================================================================================
window.addEventListener('message', function(event) {
    var item = event.data;
    if (item.key === "ui") {
        display(item.value)
    } else if (item.key === "prepareUI") {
        setBalance(item.balance)
        setStationNameAndUser(item.stationName, item.user)
        setfuelLevel(item.levelPercentage, item.liters_str)
        setTanksTier(item.currentTier, item.nextTierCost)
        setPumpPrice(item.pumpPrice)
        clearAllFuelRequests()
        loadFuelRequests(item.fuelRequests)
    } else if (item.key === "refreshFuelRequests") {
        clearAllFuelRequests()
        loadFuelRequests(item.fuelRequests)
    }
})

// ====================================================================================================
// ====================================== HTML FUNCTIONS  =============================================
// ====================================================================================================

function display(bool) {
    if (bool) {
        $("#container").show();
    } else {
        $("#container").hide();
    }
}

const fuelLevelElement = document.getElementById('fuelLevel');
const fuelPercentaje = document.getElementById('fuelPercentaje');
const fuelLiters = document.getElementById('fuelLiters');

function setBalance(balance) {
    document.getElementById("balanceAmount").innerText = "$"+balance;
}

function setStationNameAndUser(stationName, user) {
  document.getElementById("headerTitle").innerText = stationName;
  document.getElementById("userName").innerText = user;
}

function setfuelLevel(levelPercentage, liters_str) {
  fuelLevelElement.style.height = `${levelPercentage}%`;
  fuelPercentaje.innerText = `${levelPercentage}%`;
  fuelLiters.innerText = liters_str;
}

function setTanksTier(currentTier, nextTierCost) {

  const btnElement = document.getElementById('upgradeTanksButton');
  btnElement.innerText = "⬆️$"+nextTierCost;
  for (let i = 1; i <= currentTier; i++) {
    document.getElementById("tier"+i).style.backgroundColor = "rgb(67, 158, 49)";
  }

  if (currentTier == 6) {
    btnElement.style.display = "none";
  }
}

function setPumpPrice(pumpPrice) {
    document.getElementById("pumpPriceInput").value = pumpPrice;
}

function loadFuelRequests(fuelRequests) {

    /* Check if fuel requests its not an empty array or a undefined */
    if (fuelRequests == undefined || fuelRequests.length == 0) {
        return;
    } else {
        console.log(fuelRequests.length);
    }

    for (let i = 0; i < fuelRequests.length; i++) {
        const fuelRequest = fuelRequests[i];
        const requestIdElement = document.getElementById("requestId");
        const requestId = document.createElement("div");
        requestId.classList.add("cell");
        requestId.classList.add("request");
        requestId.classList.add("request"+(fuelRequest.id));
        requestId.innerText = fuelRequest.id;
        requestIdElement.appendChild(requestId);

        const requestStatusElement = document.getElementById("requestStatus");
        const requestStatus = document.createElement("div");
        requestStatus.classList.add("cell");
        requestStatus.classList.add("request");
        requestStatus.classList.add("request"+(fuelRequest.id));
        if (fuelRequest.status == 0) {
            requestStatus.innerText = "Pending";
        } else if (fuelRequest.status == 1) {
            requestStatus.innerText = "Accepted";
        } else if (fuelRequest.status == 2) {
            requestStatus.innerText = "Completed";
        }
        requestStatusElement.appendChild(requestStatus);

        const requestLitersElement = document.getElementById("requestAmount");
        const requestLiters = document.createElement("div");
        requestLiters.classList.add("cell");
        requestLiters.classList.add("request");
        requestLiters.classList.add("request"+(fuelRequest.id));
        requestLiters.innerText = fuelRequest.liters;
        requestLitersElement.appendChild(requestLiters);

        const requestBudgetElement = document.getElementById("requestBudget");
        const requestBudget = document.createElement("div");
        requestBudget.classList.add("cell");
        requestBudget.classList.add("request");
        requestBudget.classList.add("request"+(fuelRequest.id));
        requestBudget.innerText = fuelRequest.budget;
        requestBudgetElement.appendChild(requestBudget);

        const cancelRequestElement = document.getElementById("cancelRequest");
        const cancelRequest = document.createElement("div");
        cancelRequest.classList.add("cell");
        cancelRequest.classList.add("request");
        cancelRequest.classList.add("request"+(fuelRequest.id));
        console.log("Adding class request"+(fuelRequest.id))
        //cancelRequest.innerText = '<div class="cell"><button class="closeBtn cancelRequestBtn" style="height: 20px;">CANCEL</button></div>';

        
        const cell = document.createElement("div");

        cancelRequest.setAttribute("requestId", fuelRequest.id);
        cancelRequestElement.appendChild(cancelRequest);
        
        if (fuelRequest.status == 0) {
            const button = document.createElement("button");
            button.classList.add("closeBtn");
            button.classList.add("cancelRequestBtn");
            button.setAttribute("requestId", fuelRequest.id);
            button.innerText = "CANCEL";
            button.style.height = "20px";
            cell.appendChild(button);
            cancelRequest.appendChild(cell);
        } else if (fuelRequest.status == 1) {
            cell.innerText = "In progress";
            cancelRequest.appendChild(cell);
        } else if (fuelRequest.status == 2) {
            const button = document.createElement("button");
            button.classList.add("closeBtn");
            button.classList.add("cancelRequestBtn");
            button.setAttribute("requestId", fuelRequest.id);
            button.style.backgroundColor = "rgb(67, 158, 49)";
            button.innerText = "REMOVE";
            button.style.height = "20px";
            cell.appendChild(button);
            cancelRequest.appendChild(cell);
        }
    }
}

/*
function addFuelRequest(liters, budget) {
    const requestIdElement = document.getElementById("requestId");
    const requestId = document.createElement("div");
    requestId.classList.add("cell");
    requestId.classList.add("request");
    requestId.innerText = "Not loaded";
    requestIdElement.appendChild(requestId);

    const requestStatusElement = document.getElementById("requestStatus");
    const requestStatus = document.createElement("div");
    requestStatus.classList.add("cell");
    requestStatus.classList.add("request");
    requestStatus.innerText = "Not loaded";
    requestStatusElement.appendChild(requestStatus);

    const requestLitersElement = document.getElementById("requestAmount");
    const requestLiters = document.createElement("div");
    requestLiters.classList.add("cell");
    requestLiters.classList.add("request");
    requestLiters.innerText = liters;
    requestLitersElement.appendChild(requestLiters);

    const requestBudgetElement = document.getElementById("requestBudget");
    const requestBudget = document.createElement("div");
    requestBudget.classList.add("cell");
    requestBudget.classList.add("request");
    requestBudget.innerText = budget;
    requestBudgetElement.appendChild(requestBudget);

    const cancelRequestElement = document.getElementById("cancelRequest");
    const cancelRequest = document.createElement("div");
    cancelRequest.classList.add("cell");
    cancelRequest.classList.add("request");
    cancelRequest.innerText = `Try later...`;
    cancelRequestElement.appendChild(cancelRequest);
}
*/

function clearAllFuelRequests() {
    // Remove all the elements that have the class request
    var elements = document.getElementsByClassName("request");
    while(elements.length > 0){
        elements[0].parentNode.removeChild(elements[0]);
    }
}

// ====================================================================================================
// ====================================== LISTENERS FROM HTML =========================================
// ====================================================================================================
document.getElementById("logoutButton").addEventListener("click", function(){
    display(false);
    clearAllFuelRequests();
    $.post('https://manageableGasStations/logout', JSON.stringify({
        pumpPrice: document.getElementById("pumpPriceInput").value
    }));
});

document.onkeyup = function(data) {
    if (data.which == 27) {
        display(false);
        clearAllFuelRequests();
        $.post('https://manageableGasStations/logout', JSON.stringify({
            pumpPrice: document.getElementById("pumpPriceInput").value
        }));
    }
};

document.getElementById("upgradeTanksButton").addEventListener("click", function(){
    display(false);
    clearAllFuelRequests();
    $.post('https://manageableGasStations/upgradeTanks', JSON.stringify({}));
});

$(document).on('click', '.cancelRequestBtn', function() {
    // Remove the whole row
    var elements = document.getElementsByClassName("request"+$(this).attr("requestId"));
    while(elements.length > 0){
        elements[0].parentNode.removeChild(elements[0]);
    }

    $.post('https://manageableGasStations/cancelFuelRequest', JSON.stringify({
        requestId: $(this).attr("requestId")
    }));
});

document.getElementById("requestFuelButton").addEventListener("click", function(){
    if (document.getElementById("requestFuelBudgetInput").value != "" && document.getElementById("requestFuelLitersInput").value != "") {
        //addFuelRequest(document.getElementById("requestFuelLitersInput").value, document.getElementById("requestFuelBudgetInput").value);
        $.post('https://manageableGasStations/requestFuel', JSON.stringify({
            budget: document.getElementById("requestFuelBudgetInput").value,
            liters: document.getElementById("requestFuelLitersInput").value
        }));
    }
});

// When the button with id withdrawBalanceButton is clicked then send the withdrawbalance to the server
document.getElementById("withdrawBalanceButton").addEventListener("click", function(){
    setBalance(0);
    $.post('https://manageableGasStations/withdrawBalance', JSON.stringify({}));
});