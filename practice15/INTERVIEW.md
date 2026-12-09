\# Flutter Interview Questions — Lab 2



\## 1. What is Flutter?

Flutter is a framework for building applications using one codebase. In my project, I use Flutter to build the Users application. It uses widgets to create the user interface.



\## 2. What is a widget?

A widget is a basic building block of a Flutter interface. In my project, screens, buttons, lists and text elements are widgets. Widgets can be combined to create more complex interfaces.



\## 3. What is the difference between StatelessWidget and StatefulWidget?

StatelessWidget does not manage changing state, while StatefulWidget can update its state. I use StatefulWidget when a screen needs to change after user interaction. StatefulWidget works with a separate State object.



\## 4. What is setState()?

setState() tells Flutter that the widget's state has changed. It is used for local UI updates. Flutter then calls build() again to display the changes.



\## 5. What is Provider?

Provider is a package for managing and sharing application state. In my project, I use Provider to access models across different screens. It helps separate business logic from the user interface.



\## 6. What is ChangeNotifier?

ChangeNotifier is a class that notifies listeners when data changes. My models use it to update the interface after operations such as loading users. The notifyListeners() method sends these notifications.



\## 7. What is the difference between watch(), read() and select()?

watch() listens for changes and rebuilds the widget. read() accesses an object without listening, while select() listens only to a selected value. In my project, these methods help control when widgets rebuild.



\## 8. What is asynchronous programming?

Asynchronous programming allows operations to run without blocking the application. I use it when requesting data from the REST API. Dart uses Future and async/await to handle these operations.



\## 9. What is a REST API?

A REST API allows an application to communicate with a server using HTTP requests. My Users application gets user information from JSONPlaceholder. The server returns data in JSON format.



\## 10. What is the difference between watch(), read() and select()?

watch() subscribes to changes in a Provider object. read() gets the current value without subscribing, and select() subscribes to a specific property. I choose between them depending on whether the widget needs to rebuild.



\## 11. What is JSON?

JSON is a text format used to exchange structured data. My application receives JSON responses from the API and converts them into Dart objects. This makes server data easier to use in the application.



\## 12. What is a model in Flutter?

A model represents the structure of application data. In my project, the User model stores information about users. It helps convert JSON data into Dart objects.



\## 13. What is the Repository Pattern?

The Repository Pattern separates data access from business logic. My project uses UserRepository to work with user data. This makes it possible to change the data source without changing the screen.



\## 14. What is the difference between int and double in JSON?

int represents whole numbers, while double represents decimal numbers. When parsing JSON, a number can arrive as either type. I use safe conversion such as num.toDouble() when a decimal value is required.



\## 15. What is Dependency Injection?

Dependency Injection means providing an object with the dependencies it needs. My repository receives an HTTP client through its constructor. This makes testing easier because I can provide a fake client.



\## 16. What is the difference between a real and fake repository?

A real repository communicates with an actual data source. A fake repository returns prepared data without making real network requests. I use fake implementations for testing and demo mode.



\## 17. What is exception handling?

Exception handling allows an application to respond to errors instead of crashing. My ApiClient maps network and API problems into ApiException types. The application can then show an appropriate error state.



\## 18. What is local storage?

Local storage saves information directly on the device. My project uses SharedPreferences for settings and secure storage for the authentication token. This allows some information to remain available after restarting the application.



\## 19. What is caching?

Caching means temporarily saving data for future use. My application uses a local file cache for the users list. It can display saved data when the network is unavailable.



\## 20. What is the difference between unit testing and widget testing?

Unit testing checks a small part of the application, such as a model or function. Widget testing checks how a widget behaves and appears. My project uses both types to check application logic and interface behavior.



\---



\# Three Interview Stories



\## 1. A Bug Story



While working on my Users application, I needed to handle situations when the internet connection was unavailable. At first, I focused on loading users from the API, but I also needed to consider what happens when the request fails. I used exception handling and a local cache to make the application more reliable. The application can use saved data when the network is unavailable. After this, I learned to think about error cases before finishing a feature.



\## 2. A Design Decision



I chose Provider instead of using setState() for all application state. setState() is useful for small local changes, but my application has data that needs to be shared between screens. Provider and ChangeNotifier make it easier to manage this shared state. Another important decision was using repositories and interfaces. This allows me to replace the real repository with a fake one during testing.



\## 3. One Thing I Would Do Differently



If I started Lab 2 again, I would create the fake repository and tests earlier. I would first define the data structure and repository interface, then build the screens using prepared data. After that, I would connect the real API. This approach would make development and debugging easier. It would also help me find problems earlier.

