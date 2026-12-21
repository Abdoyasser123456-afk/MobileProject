package com.example.mobileproject

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.mobileproject.ui.theme.MobileProjectTheme
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Scaffold
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.foundation.layout.Row
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.rememberCoroutineScope
import kotlinx.coroutines.launch
import androidx.compose.runtime.collectAsState
import android.content.Intent
import androidx.compose.ui.platform.LocalContext



data class ChatMessage(val text: String, val isUser: Boolean)

private data class AgentOrderItem(val dishId: Long, val quantity: Int)

private data class AgentOrder(val visibleReply: String, val items: List<AgentOrderItem>)

private fun AgentOrder(response: String): AgentOrder? {
    val commandRegex = Regex("""(?m)^\s*\|\|ORDER\|([^\r\n]+)\s*$""")

    val match = commandRegex.find(response) ?: return null

    val items = mutableListOf<AgentOrderItem>()

    for (part in match.groupValues[1].split(",")) {
        val values = part.trim().split(":")

        if (values.size != 2) return null

        val dishId = values[0].toLongOrNull() ?: return null

        val quantity = values[1].toIntOrNull() ?: return null

        if (quantity <= 0) return null

        items.add(AgentOrderItem(dishId, quantity))
    }

    val visibleReply = response.replace(match.value, "").trim()

    return AgentOrder(visibleReply = visibleReply, items = items)
}

private data class FavoriteAction(val dishId: Long, val visibleReply: String)

private fun FavoriteAction(response: String): FavoriteAction? {
    val commandRegex = Regex("""(?m)^\s*\|\|FAVORITE\|ADD\|(\d+)\s*$""")

    val match = commandRegex.find(response) ?: return null

    val dishId = match.groupValues[1].toLongOrNull() ?: return null

    return FavoriteAction(dishId = dishId, visibleReply = response.replace(match.value, "").trim())
}

private data class FavoriteRemove(val dishId: Long)

private fun RemoveFavorite(response: String): FavoriteRemove? {
    val commandRegex = Regex("""(?m)^\s*\|\|FAVORITE\|REMOVE\|(\d+)\s*$""")

    val match = commandRegex.find(response) ?: return null

    val dishId = match.groupValues[1].toLongOrNull() ?: return null

    return FavoriteRemove(dishId = dishId)
}

private data class CartAction(val dishId: Long, val quantity: Int?, val removeAll: Boolean, val visibleReply: String)

private fun CartAction(response: String): CartAction? {
    val removeAllRegex = Regex("""(?m)^\s*\|\|CART_REMOVE_ALL\|(\d+)\|\|\s*$""")

    val removeAll = removeAllRegex.find(response)

    if (removeAll != null) {
        val dishId = removeAll.groupValues[1].toLongOrNull() ?: return null

        return CartAction(dishId = dishId, quantity = null, removeAll = true, visibleReply = response.replace(removeAll.value, "").trim())
    }

    val removeQuantityRegex = Regex("""(?m)^\s*\|\|CART_REMOVE\|(\d+)\|(\d+)\|\|\s*$""")

    val removeQuantityMatch = removeQuantityRegex.find(response) ?: return null

    val dishId = removeQuantityMatch.groupValues[1].toLongOrNull() ?: return null

    val quantity = removeQuantityMatch.groupValues[2].toIntOrNull() ?: return null

    if (quantity <= 0) return null

    return CartAction(dishId = dishId, quantity = quantity, removeAll = false, visibleReply = response.replace(removeQuantityMatch.value, "").trim())
}
class LLMAgentActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        val db = AppDatabase.getDatabase(this)
        val userId = intent.getLongExtra("userId", -1L)

        super.onCreate(savedInstanceState)

        setContent { MobileProjectTheme {AgentScreen(db = db, userId = userId) } }
    }
}

private data class Navigation(val destination: String, val visibleReply: String)

private fun Navigation(response: String): Navigation? {
    val commandRegex = Regex("""(?m)^\s*\|\|NAVIGATE\|(MENU|FAVORITES|CART|CHECKOUT|PROFILE|ORDER_HISTORY)\|\|\s*$""")
    val match = commandRegex.find(response) ?: return null

    return Navigation(destination = match.groupValues[1], visibleReply = response.replace(match.value, "").trim())
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AgentScreen(db: AppDatabase, userId: Long) {
    var userMessage by remember { mutableStateOf("") }
    val messages = remember { mutableStateListOf<ChatMessage>() }
    var isSending by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val dishes by db.dishDao().getAllDishes().collectAsState(initial = emptyList())
    val context = LocalContext.current
    val favouriteItems by db.favouriteDao().getFavourites(userId).collectAsState(initial = emptyList())
    val favouriteDishes = dishes.filter { dish -> favouriteItems.any { it.dishId == dish.id } }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = "FoodHub Assistant",
                        color = MaterialTheme.colorScheme.onPrimary
                    )
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primary
                )
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            LazyColumn(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(messages) { message ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = if (message.isUser) {
                            Arrangement.End
                        } else {
                            Arrangement.Start
                        }
                    ) {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = if (message.isUser) {
                                MaterialTheme.colorScheme.primary
                            } else {
                                MaterialTheme.colorScheme.surfaceVariant
                            }
                        ) {
                            Text(
                                text = message.text,
                                modifier = Modifier.padding(12.dp),
                                color = if (message.isUser) {
                                    MaterialTheme.colorScheme.onPrimary
                                } else {
                                    MaterialTheme.colorScheme.onSurfaceVariant
                                }
                            )
                        }
                    }
                }
            }

            OutlinedTextField(
                value = userMessage,
                onValueChange = { userMessage = it },
                label = { Text("Order") },
                modifier = Modifier.fillMaxWidth()
            )

            Button(
                onClick = {
                    val message = userMessage.trim()

                    if (message.isNotEmpty() && !isSending) {
                        val previousMessages = messages.toList()

                        messages.add(ChatMessage(text = message, isUser = true))
                        userMessage = ""
                        isSending = true

                        scope.launch {
                            try {
                                val user = db.userDao().getUserById(userId)

                                val currentCart = if (userId != -1L) {
                                    db.cartDao().getCartItemsList(userId)
                                } else {
                                    emptyList()
                                }

                                val reply = LLM.sendMessage(message = message, dishes = dishes, history = previousMessages, favorites = favouriteDishes, cartItems = currentCart, userName = user?.name ?: "Not exist")

                                val nav = Navigation(reply)

                                if (nav != null) {
                                    val pageName = when (nav.destination) {
                                        "MENU" -> "menu"
                                        "FAVORITES" -> "favorites"
                                        "CART" -> "cart"
                                        "CHECKOUT" -> "checkout"
                                        "PROFILE" -> "profile"
                                        "ORDER_HISTORY" -> "order history"
                                        else -> "page"
                                    }

                                    messages.add(ChatMessage(text = nav.visibleReply.ifBlank { "Opening $pageName." }, isUser = false))

                                    val pageIntent = when (nav.destination) {
                                        "MENU" -> Intent(context, MenuActivity::class.java)
                                        "FAVORITES" -> Intent(context, FavouritesActivity::class.java)
                                        "CART" -> Intent(context, CartActivity::class.java)
                                        "CHECKOUT" -> Intent(context, CheckoutActivity::class.java)
                                        "PROFILE" -> Intent(context, ProfileActivity::class.java)
                                        "ORDER_HISTORY" -> Intent(context, OrderHistoryActivity::class.java)
                                        else -> null
                                    }

                                    pageIntent?.let { it.putExtra("userId", userId)
                                        context.startActivity(it)
                                    }
                                } else {
                                    if (reply.trim().endsWith("||CLEAR_ALL_CART||")) {
                                        if (userId == -1L) {
                                            throw IllegalStateException("User session is invalid.")
                                        }

                                        db.cartDao().clearCart(userId)
                                        messages.add(ChatMessage(text = "Your cart has been cleared.", isUser = false))

                                        return@launch
                                    }

                                    if (reply.trim().endsWith("||FAVORITE|CLEAR_ALL||")) {
                                        if (userId == -1L) {
                                            throw IllegalStateException("User session is invalid.")
                                        }

                                        db.favouriteDao().clearFavourites(userId)
                                        messages.add(ChatMessage(text = "Your favorites have been cleared.", isUser = false))

                                        return@launch
                                    }

                                    val cartAction = CartAction(reply)

                                    if (cartAction != null) {
                                        if (userId == -1L) {
                                            throw IllegalStateException("User session is invalid.")
                                        }

                                        val cartItem = db.cartDao().getCartItem(userId = userId, dishId = cartAction.dishId)

                                        if (cartItem == null) {
                                            messages.add(ChatMessage(text = "That dish isn't in your cart.", isUser = false))

                                        } else if (cartAction.removeAll) {
                                            db.cartDao().deleteItem(cartItem.id)

                                            messages.add(ChatMessage(text = "Removed ${cartItem.name} from your cart.", isUser = false))
                                        } else {
                                            val requestedQuantity = cartAction.quantity!!
                                            val removedQuantity =
                                                minOf(requestedQuantity, cartItem.qty)
                                            val remainingQuantity = cartItem.qty - removedQuantity

                                            if (remainingQuantity == 0) {
                                                db.cartDao().deleteItem(cartItem.id)

                                                messages.add(ChatMessage(text = "Removed all ${cartItem.name} from your cart.", isUser = false))

                                            } else {
                                                db.cartDao().updateQty(itemId = cartItem.id, newQty = remainingQuantity)

                                                messages.add(ChatMessage(text = "Removed $removedQuantity ${cartItem.name}. $remainingQuantity remain in your cart.", isUser = false))
                                            }
                                        }
                                    } else {

                                        val sLastOrder = reply.trim().endsWith("||SHOW_LAST_ORDER||")

                                        if (sLastOrder) {
                                            if (userId == -1L) {
                                                throw IllegalStateException("User session is invalid.")
                                            }

                                            val lastOrder = db.orderDao().getLastOrder(userId)

                                            if (lastOrder == null || lastOrder.items.isEmpty()) {
                                                messages.add(
                                                    ChatMessage(
                                                        text = "You didn't made any order yet.",
                                                        isUser = false
                                                    )
                                                )
                                            } else {
                                                val itemsText = lastOrder.items.joinToString("\n") { item -> "• ${item.qty} × ${item.dishName} — ${item.price}" }

                                                val orderText = "Your latest order (#${lastOrder.order.id})\n" + "$itemsText\n" + "Total: ${lastOrder.order.totalAmount}\n" + "Status: ${lastOrder.order.status}"

                                                messages.add(ChatMessage(text = orderText, isUser = false))
                                            }
                                        } else {
                                            val removeFavorite = RemoveFavorite(reply)

                                            if (removeFavorite != null) {
                                                if (userId == -1L) {
                                                    throw IllegalStateException("User session is invalid.")
                                                }

                                                val isFavorite = db.favouriteDao().isFavourite(dishId = removeFavorite.dishId, userId = userId)

                                                if (!isFavorite) {
                                                    messages.add(ChatMessage(text = "That dish isn't in your favorites.", isUser = false))
                                                } else {
                                                    db.favouriteDao().removeFavourite(dishId = removeFavorite.dishId, userId = userId)

                                                    val dishName = dishes.find { it.id == removeFavorite.dishId }?.name ?: "The dish"

                                                    messages.add(ChatMessage(text = "Removed $dishName from your favorites.", isUser = false))
                                                }
                                            } else {
                                                val favoriteAction = FavoriteAction(reply)

                                                if (favoriteAction != null) {
                                                    if (userId == -1L) {
                                                        throw IllegalStateException("User session is invalid.")
                                                    }

                                                    val dish =
                                                        dishes.find { it.id == favoriteAction.dishId } ?: throw IllegalArgumentException("The dish is not in the menu.")

                                                    val alreadyFavorite = db.favouriteDao().isFavourite(dishId = dish.id, userId = userId)

                                                    if (!alreadyFavorite) {
                                                        db.favouriteDao().addFavourite(FavouriteItem(userId = userId, dishId = dish.id))
                                                    }

                                                    val favoriteReply = if (alreadyFavorite) { "${dish.name} is already in your favorites."

                                                    } else {
                                                        favoriteAction.visibleReply.ifBlank { "Added ${dish.name} to your favorites." }
                                                    }

                                                    messages.add(ChatMessage(text = favoriteReply, isUser = false))
                                                } else {
                                                    val Order = AgentOrder(reply)

                                                    if (Order == null) {
                                                        messages.add(ChatMessage(text = reply, isUser = false))

                                                    } else {
                                                        if (userId == -1L) {
                                                            throw IllegalStateException("User session is invalid.")
                                                        }

                                                        val orderedDishes =
                                                            Order.items.map { orderItem ->
                                                                val dish = dishes.find { it.id == orderItem.dishId } ?: throw IllegalArgumentException("An ordered dish is not in the menu.")
                                                                orderItem to dish
                                                            }

                                                        orderedDishes.forEach { (orderItem, dish) ->
                                                            db.cartDao().addToCart(CartItem(userId = userId, dishId = dish.id, name = dish.name, price = dish.price, qty = orderItem.quantity))

                                                        }

                                                        val replyText = Order.visibleReply.ifBlank { "Your order is in the cart. Review or edit it before checkout." }

                                                        messages.add(ChatMessage(text = replyText, isUser = false))

                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            } catch (error: Exception) {
                                messages.add(ChatMessage(text = "Request failed: ${error.message ?: "Unknown error"}", isUser = false))
                            } finally {
                                isSending = false
                            }
                        }
                    }

                },
                enabled = userMessage.isNotBlank() && !isSending,
                modifier = Modifier.fillMaxWidth()
            ) {
                Text(if (isSending) "Sending" else "Send")
            }
        }
    }
}